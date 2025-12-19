@IsTest
private class ProductZoningServiceTest {
    private static Product2 createProduct(String productCode, String family) {
        Product2 product = new Product2(
            Name = 'Test ' + productCode,
            ProductCode = productCode,
            Family = family,
            IsActive = true
        );
        insert product;
        return product;
    }

    private static String invokeService(String productCode, String countryCode) {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/ProductZoning';
        req.httpMethod = 'GET';
        if (productCode != null) {
            req.addParameter('ProductCode', productCode);
        }
        if (countryCode != null) {
            req.headers.put('CountryCode', countryCode);
        }

        RestContext.request = req;
        RestContext.response = new RestResponse();
        return ProductZoningService.getFlyZone();
    }

    @IsTest
    static void returnsZoneWithDefaultCountry() {
        createProduct('PRD-US', 'Drone');

        String result = invokeService('PRD-US', null);
        System.assertEquals('Zone A', result);
    }

    @IsTest
    static void honorsCountryCodeHeader() {
        createProduct('PRD-DE', 'Drone');

        String result = invokeService('PRD-DE', 'DE');
        System.assertEquals('Zone B', result);
    }

    @IsTest
    static void returnsMissingProductMessageWhenNoCodeProvided() {
        String result = invokeService(null, null);
        System.assertEquals('ProductCode is missing or doesn\'t exist', result);
    }

    @IsTest
    static void returnsMissingProductMessageWhenProductNotFound() {
        String result = invokeService('UNKNOWN', null);
        System.assertEquals('ProductCode is missing or doesn\'t exist', result);
    }

    @IsTest
    static void returnsLocalAuthorityMessageWhenNoMapping() {
        createProduct('PRD-NO-MAP', 'Plane');

        String result = invokeService('PRD-NO-MAP', 'US');
        System.assertEquals('Confirm with the local authorities', result);
    }
}
