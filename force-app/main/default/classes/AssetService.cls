@RestResource(urlMapping='/lost')
global with sharing class AssetService {
    /**
     * POST /services/apexrest/lost
     * Body: {"assetIdentifier":"<AssetNumber>"}
     *
     * Returns:
     * - Claim number (Claim__c.Name) when filed
     * - '<claim number> already filed.' when a loss claim exists
     * - 'No coverage. Asset status adjusted to Lost.' when not insured
     * - 'No device found.' when identifier missing/unknown
     */
    @HttpPost
    global static String reportLostDevice() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        String requestBody = req.requestBody.toString();

        Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
        
        String assetIdentifier = (String) jsonMap.get('assetIdentifier');
        
        if (assetIdentifier == null){
            return 'No device found.' ; 
        }

        return reportLostDevice(assetIdentifier);
    }

    global static String reportLostDevice(String assetIdentifier){
        List<sObject> assets = [SELECT Asset_Identifier__c , Status , 
                (SELECT Id, Coverage__c, Active__c 
                    FROM Insurances__r) , 
                (SELECT Id, Name , Type__c , Status__c 
                    FROM Claims__r)
            from Asset where Asset_Identifier__c = :assetIdentifier limit 1]; 

        if(assets.isEmpty()){
            return 'No device found.' ; 
        }

        Asset asset = (Asset) assets[0];

        // Claim Already Filed: If there's already a claim of type Loss
        if(!asset.Claims__r.isEmpty()){
             return asset.Claims__r[0].Name + ' already filed.' ; 
        }
        // No Coverage: If a device is not insured
        if(asset.Insurances__r.isEmpty() || !asset.Insurances__r[0].Active__c || asset.Insurances__r[0].Coverage__c != 'Comprehensive'){
            asset.Status = 'Lost';
            update asset;
            return 'No coverage. Asset status adjusted to Lost.';
        }
        // Claim Number: Test with an asset record which has an active comprehensive insurance coverage,
        asset.Status = 'Lost';
        update asset;

        Claim__c newClaim = new Claim__c(
            Asset__c = asset.Id,
            Type__c = 'Loss',
            Status__c = 'New',
            Insurance__c = asset.Insurances__r[0].Id
        );
        insert newClaim;
        
        // Query to get the auto-generated claim number
        Claim__c insertedClaim = [SELECT Name FROM Claim__c WHERE Id = :newClaim.Id];
        
        return insertedClaim.Name;
    }
}
