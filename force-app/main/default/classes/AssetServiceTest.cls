@IsTest
private class AssetServiceTest {
    private static Account createAccount() {
        Account account = new Account(Name = 'Test Account');
        insert account;
        return account;
    }

    private static Contact createContact(Id accountId) {
        Contact contact = new Contact(
            LastName = 'Test Contact',
            AccountId = accountId
        );
        insert contact;
        return contact;
    }

    private static Asset createAsset(String identifier) {
        Account account = createAccount();
        Contact contact = createContact(account.Id);
        Asset asset = new Asset(
            Name = 'Test Asset ' + identifier,
            Asset_Identifier__c = identifier,
            Status = 'Installed',
            AccountId = account.Id,
            ContactId = contact.Id
        );
        insert asset;
        return asset;
    }

    private static Insurance__c createInsurance(Id assetId, Boolean isActive, String coverage) {
        Insurance__c insurance = new Insurance__c(
            Asset__c = assetId,
            Active__c = isActive,
            Coverage__c = coverage
        );
        insert insurance;
        return insurance;
    }

    private static String invokeRest(String assetIdentifier) {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/lost';
        req.httpMethod = 'POST';
        if (assetIdentifier == null) {
            req.requestBody = Blob.valueOf('{}');
        } else {
            req.requestBody = Blob.valueOf('{"assetIdentifier":"' + assetIdentifier + '"}');
        }

        RestContext.request = req;
        RestContext.response = new RestResponse();
        return AssetService.reportLostDevice();
    }

    @IsTest
    static void returnsNoDeviceFoundWhenIdentifierMissing() {
        String result = invokeRest(null);
        System.assertEquals('No device found.', result);
    }

    @IsTest
    static void returnsNoDeviceFoundWhenAssetMissing() {
        String result = AssetService.reportLostDevice('UNKNOWN');
        System.assertEquals('No device found.', result);
    }

    @IsTest
    static void returnsAlreadyFiledWhenClaimExists() {
        Asset asset = createAsset('ASSET-CLAIM');
        insert new Claim__c(
            Name = 'CL-1001',
            Asset__c = asset.Id,
            Type__c = 'Loss',
            Status__c = 'Open'
        );

        String result = AssetService.reportLostDevice('ASSET-CLAIM');
        System.assertEquals('CL-1001 already filed.', result);
    }

    @IsTest
    static void returnsNoCoverageAndUpdatesStatusWhenNoInsurance() {
        Asset asset = createAsset('ASSET-NO-COVER');
        
        String result = AssetService.reportLostDevice('ASSET-NO-COVER');
        System.assertEquals('No coverage. Asset status adjusted to Lost.', result);

        Asset updatedAsset = [SELECT Status FROM Asset WHERE Id = :asset.Id];
        System.assertEquals('Lost', updatedAsset.Status);
    }

    @IsTest
    static void createsClaimWhenCoverageIsActiveAndComprehensive() {
        Asset asset = createAsset('ASSET-COVERED');
        createInsurance(asset.Id, true, 'Comprehensive');

        String result = AssetService.reportLostDevice('ASSET-COVERED');

        Claim__c createdClaim = [
            SELECT Name, Asset__c, Insurance__c
            FROM Claim__c
            WHERE Asset__c = :asset.Id
            LIMIT 1
        ];
        System.assertEquals(createdClaim.Name, result);

        Asset updatedAsset = [SELECT Status FROM Asset WHERE Id = :asset.Id];
        System.assertEquals('Lost', updatedAsset.Status);
    }
}
