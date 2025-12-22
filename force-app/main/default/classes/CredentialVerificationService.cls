global class CredentialVerificationService {
    webservice static String verifyCredential(String lastName, String certification_name){
        // Validate input parameters
        if (String.isBlank(lastName) || String.isBlank(certification_name)) {
            return 'No record found';
        }
        
        // Query for Contact with matching Last Name and related Contact Certification
        List<Contact> contacts = [
            SELECT Id, LastName,
                (SELECT Id, Name, isActive__c
                 FROM Contact_Certifications__r 
                 WHERE Name = :certification_name
                 LIMIT 1)
            FROM Contact 
            WHERE LastName = :lastName
            LIMIT 1
        ];
        
        // Check if contact exists
        if (contacts.isEmpty()) {
            return 'No record found';
        }
        
        Contact operator = contacts[0];
        
        // Check if contact certification exists
        if (operator.Contact_Certifications__r.isEmpty()) {
            return 'No record found';
        }
        
        Contact_Certification__c certification = operator.Contact_Certifications__r[0];
        
        // Return status based on isActive__c field
        if (certification.isActive__c == true) {
            return 'Valid';
        } else {
            return 'Needs Renewal';
        }
    }
}