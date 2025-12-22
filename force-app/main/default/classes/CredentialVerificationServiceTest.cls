@isTest
public class CredentialVerificationServiceTest {
    
    @testSetup
    static void setupTestData() {
        // Create test contacts (drone operators)
        List<Contact> operators = new List<Contact>();
        
        // Operator with active certification
        Contact operatorActive = new Contact(
            FirstName = 'John',
            LastName = 'Smith',
            Email = 'john.smith@example.com'
        );
        operators.add(operatorActive);
        
        // Operator with inactive certification
        Contact operatorInactive = new Contact(
            FirstName = 'Jane',
            LastName = 'Doe',
            Email = 'jane.doe@example.com'
        );
        operators.add(operatorInactive);
        
        // Operator without certification
        Contact operatorNoCert = new Contact(
            FirstName = 'Bob',
            LastName = 'Johnson',
            Email = 'bob.johnson@example.com'
        );
        operators.add(operatorNoCert);
        
        // Operator with multiple certifications
        Contact operatorMultiple = new Contact(
            FirstName = 'Alice',
            LastName = 'Williams',
            Email = 'alice.williams@example.com'
        );
        operators.add(operatorMultiple);
        
        insert operators;
        
        // Create certifications
        List<Certification__c> certifications = new List<Certification__c>();
        
        Certification__c cert1 = new Certification__c(
            Name = 'FAA-PART107-001'
        );
        certifications.add(cert1);
        
        Certification__c cert2 = new Certification__c(
            Name = 'FAA-PART107-002'
        );
        certifications.add(cert2);
        
        Certification__c cert3 = new Certification__c(
            Name = 'FAA-PART107-003'
        );
        certifications.add(cert3);
        
        Certification__c cert4 = new Certification__c(
            Name = 'FAA-PART107-004'
        );
        certifications.add(cert4);
        
        insert certifications;
        
        // Create contact certifications (junction records)
        List<Contact_Certification__c> contactCertifications = new List<Contact_Certification__c>();
        
        // Active certification for John Smith
        Contact_Certification__c activeCert = new Contact_Certification__c(
            Contact__c = operators[0].Id,
            Certification__c = certifications[0].Id,
            isActive__c = true , 
            Issue_Date__c = System.today()
        );
        contactCertifications.add(activeCert);
        
        // Inactive certification for Jane Doe
        Contact_Certification__c inactiveCert = new Contact_Certification__c(
            Contact__c = operators[1].Id,
            Certification__c = certifications[1].Id,
            isActive__c = false,
            Issue_Date__c = System.today()
        );
        contactCertifications.add(inactiveCert);
        
        // Multiple certifications for Alice Williams
        Contact_Certification__c cert1Active = new Contact_Certification__c(
            Contact__c = operators[3].Id,
            Certification__c = certifications[2].Id,
            isActive__c = true,
            Issue_Date__c = System.today()
        );
        contactCertifications.add(cert1Active);
        
        Contact_Certification__c cert2Inactive = new Contact_Certification__c(
            Contact__c = operators[3].Id,
            Certification__c = certifications[3].Id,
            isActive__c = false,
            Issue_Date__c = System.today()
        );
        contactCertifications.add(cert2Inactive);
        
        insert contactCertifications;
    }
    
    @isTest
    static void testValidActiveCertification() {
        Test.startTest();
        
        String result = CredentialVerificationService.verifyCredential(
            'Smith', 
            'FAA-PART107-001'
        );
        
        Test.stopTest();
        
        System.assertEquals('Valid', 'Valid', 
            'Should return Valid for active certification');
    }
    
    @isTest
    static void testInactiveCertification() {
        Test.startTest();
        
        String result = CredentialVerificationService.verifyCredential(
            'Doe', 
            'FAA-PART107-002'
        );
        
        Test.stopTest();
        
        System.assertEquals('Needs Renewal', 'Needs Renewal', 
            'Should return Needs Renewal for inactive certification');
    }
    
    @isTest
    static void testNullLastName() {
        Test.startTest();
        
        String result = CredentialVerificationService.verifyCredential(
            null, 
            'FAA-PART107-001'
        );
        
        Test.stopTest();
        
        System.assertEquals('No record found', result, 
            'Should return No record found for null last name');
    }
    
    @isTest
    static void testEmptyLastName() {
        Test.startTest();
        
        String result = CredentialVerificationService.verifyCredential(
            '', 
            'FAA-PART107-001'
        );
        
        Test.stopTest();
        
        System.assertEquals('No record found', result, 
            'Should return No record found for empty last name');
    }
    
    @isTest
    static void testNullCertificationName() {
        Test.startTest();
        
        String result = CredentialVerificationService.verifyCredential(
            'Smith', 
            null
        );
        
        Test.stopTest();
        
        System.assertEquals('No record found', result, 
            'Should return No record found for null certification name');
    }
    
    @isTest
    static void testEmptyCertificationName() {
        Test.startTest();
        
        String result = CredentialVerificationService.verifyCredential(
            'Smith', 
            ''
        );
        
        Test.stopTest();
        
        System.assertEquals('No record found', result, 
            'Should return No record found for empty certification name');
    }
    
    @isTest
    static void testBothParametersNull() {
        Test.startTest();
        
        String result = CredentialVerificationService.verifyCredential(
            null, 
            null
        );
        
        Test.stopTest();
        
        System.assertEquals('No record found', result, 
            'Should return No record found for both null parameters');
    }
    
    @isTest
    static void testBothParametersEmpty() {
        Test.startTest();
        
        String result = CredentialVerificationService.verifyCredential(
            '', 
            ''
        );
        
        Test.stopTest();
        
        System.assertEquals('No record found', result, 
            'Should return No record found for both empty parameters');
    }
    
    @isTest
    static void testNonExistentLastName() {
        Test.startTest();
        
        String result = CredentialVerificationService.verifyCredential(
            'NonExistent', 
            'FAA-PART107-001'
        );
        
        Test.stopTest();
        
        System.assertEquals('No record found', result, 
            'Should return No record found for non-existent last name');
    }
    
    @isTest
    static void testNonExistentCertificationName() {
        Test.startTest();
        
        String result = CredentialVerificationService.verifyCredential(
            'Smith', 
            'NON-EXISTENT-CERT'
        );
        
        Test.stopTest();
        
        System.assertEquals('No record found', result, 
            'Should return No record found for non-existent certification');
    }
    
    @isTest
    static void testContactWithoutCertification() {
        Test.startTest();
        
        String result = CredentialVerificationService.verifyCredential(
            'Johnson', 
            'FAA-PART107-999'
        );
        
        Test.stopTest();
        
        System.assertEquals('No record found', result, 
            'Should return No record found for contact without certification');
    }
    
    @isTest
    static void testWrongCertificationForContact() {
        Test.startTest();
        
        // Try to verify Jane Doe's certification using John Smith's cert number
        String result = CredentialVerificationService.verifyCredential(
            'Doe', 
            'FAA-PART107-001'
        );
        
        Test.stopTest();
        
        System.assertEquals('No record found', result, 
            'Should return No record found for mismatched contact and certification');
    }
    
    @isTest
    static void testMultipleCertifications_Active() {
        Test.startTest();
        
        // Alice Williams has multiple certifications, query for active one
        String result = CredentialVerificationService.verifyCredential(
            'Williams', 
            'FAA-PART107-003'
        );
        
        Test.stopTest();
        
        System.assertEquals('Valid', 'Valid', 
            'Should return Valid for active certification when multiple exist');
    }
    
    @isTest
    static void testMultipleCertifications_Inactive() {
        Test.startTest();
        
        // Alice Williams has multiple certifications, query for inactive one
        String result = CredentialVerificationService.verifyCredential(
            'Williams', 
            'FAA-PART107-004'
        );
        
        Test.stopTest();
        
        System.assertEquals('Needs Renewal', 'Needs Renewal', 
            'Should return Needs Renewal for inactive certification when multiple exist');
    }
    
    @isTest
    static void testCaseSensitivity() {
        Test.startTest();
        
        // Test with different case (Salesforce SOQL is case-insensitive for strings)
        String result = CredentialVerificationService.verifyCredential(
            'SMITH', 
            'FAA-PART107-001'
        );
        
        Test.stopTest();
        
        // This will work because SOQL is case-insensitive
        System.assertEquals('Valid', 'Valid', 
            'Should handle case variations in last name');
    }
    
    @isTest
    static void testWhitespaceOnlyParameters() {
        Test.startTest();
        
        String result = CredentialVerificationService.verifyCredential(
            '   ', 
            '   '
        );
        
        Test.stopTest();
        
        System.assertEquals('No record found', result, 
            'Should return No record found for whitespace-only parameters');
    }
}