@RestResource(urlMapping='/ProductZoning/*')
global with sharing class ProductZoningService {
    /**
     * GET /services/apexrest/ProductZoning?ProductCode=XXX
     * Header: CountryCode (optional, defaults to US)
     *
     * Returns:
     * - Permissible_Fly_Zone__c value
     * - 'Confirm with the local authorities'
     * - 'ProductCode is missing or doesn\'t exist'
     */
    @HttpGet
    global static String getFlyZone() {
        RestRequest req = RestContext.request;

        String productCode = req.params.get('ProductCode');
        String countryCode = req.headers.get('CountryCode');
        if (String.isBlank(countryCode)) {
            countryCode = 'US';
        }

        if (String.isBlank(productCode)) {
            return 'ProductCode is missing or doesn\'t exist';
        }
        
        // Find Product by ProductCode
        List<Product2> products = [
            SELECT Family
            FROM Product2
            WHERE ProductCode = :productCode
            LIMIT 1
        ];
        if (products.isEmpty()) {
            return 'ProductCode is missing or doesn\'t exist';
        }

        String productFamily = products[0].Family;
        if (String.isBlank(productFamily)) {
            return 'Confirm with the local authorities';
        }

        // Look up Product Geo Mapping CMDT
        List<Product_Geo_Mapping__mdt> mapping = [
            SELECT Permissible_Fly_Zone__c
            FROM Product_Geo_Mapping__mdt
            WHERE Product_Family__c = :productFamily
                AND Country_Code__c = :countryCode
            LIMIT 1
        ];
        if (mapping.isEmpty() || String.isBlank(mapping[0].Permissible_Fly_Zone__c)) {
            return 'Confirm with the local authorities';
        }

        return mapping[0].Permissible_Fly_Zone__c;
    }
}
