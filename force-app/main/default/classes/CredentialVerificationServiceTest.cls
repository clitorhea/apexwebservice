@isTest
private class CredentialVerificationServiceTest {
    private static Contact createContact(String lastName) {
        Contact contact = new Contact(LastName = lastName);
        insert contact;
        return contact;
    }

    private static Contact_Certification__c createCertification(
        Id contactId,
        Boolean isActive
    ) {
        Certification__c certType = new Certification__c(
            Name = 'Cert ' + String.valueOf(DateTime.now().getTime())
        );
        insert certType;

        Contact_Certification__c certification = new Contact_Certification__c(
            Contact__c = contactId,
            Certification__c = certType.Id,
            Issue_Date__c = Date.today(),
            isActive__c = isActive
        );
        insert certification;
        return [
            SELECT Name
            FROM Contact_Certification__c
            WHERE Id = :certification.Id
            LIMIT 1
        ];
    }

    @IsTest
    static void returnsNoRecordFoundWhenInputsBlank() {
        System.assertEquals('No record found', CredentialVerificationService.verifyCredential(null, 'Cert A'));
        System.assertEquals('No record found', CredentialVerificationService.verifyCredential('Smith', null));
        System.assertEquals('No record found', CredentialVerificationService.verifyCredential(' ', ' '));
    }

    @IsTest
    static void returnsNoRecordFoundWhenNoContactFound() {
        String result = CredentialVerificationService.verifyCredential('Missing', 'Cert A');
        System.assertEquals('No record found', result);
    }

    @IsTest
    static void returnsNoRecordFoundWhenCertificationMissing() {
        createContact('Smith');

        String result = CredentialVerificationService.verifyCredential('Smith', 'Cert A');
        System.assertEquals('No record found', result);
    }

    @IsTest
    static void returnsNoRecordFoundWhenCertificationNameDoesNotMatch() {
        Contact contact = createContact('Jones');
        createCertification(contact.Id, true);

        String result = CredentialVerificationService.verifyCredential('Jones', 'Cert A');
        System.assertEquals('No record found', result);
    }

    @IsTest
    static void returnsValidWhenCertificationActive() {
        Contact contact = createContact('Taylor');
        Contact_Certification__c certification = createCertification(contact.Id, true);

        String result = CredentialVerificationService.verifyCredential('Taylor', certification.Name);
        System.assertEquals('Valid', result);
    }

    @IsTest
    static void returnsNeedsRenewalWhenCertificationInactive() {
        Contact contact = createContact('Lee');
        Contact_Certification__c certification = createCertification(contact.Id, false);

        String result = CredentialVerificationService.verifyCredential('Lee', certification.Name);
        System.assertEquals('Needs Renewal', result);
    }
}
