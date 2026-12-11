// 0. CLEANUP EXISTING DATA SAFELY DYNAMICALLY
List<String> objectsToClean = new List<String>{
    'Integration_Log__c', 'Payment__c', 'Flight_Booking__c', 
    'Loyalty_Member__c', 'Flight__c', 'Aircraft__c', 
    'Route__c', 'Airport__c'
};
for (String objName : objectsToClean) {
    if (Schema.getGlobalDescribe().containsKey(objName.toLowerCase())) {
        try {
            Database.delete(Database.query('SELECT Id FROM ' + objName + ' LIMIT 10000'), false);
        } catch (Exception e) {}
    }
}
try {
    delete [SELECT Id FROM Contact WHERE Email LIKE '%@airindia-sample.com' LIMIT 10000];
} catch (Exception e) {}

// Helper function to safely populate fields if present
Map<String, Schema.SObjectType> gd = Schema.getGlobalDescribe();

// 1. AIRPORTS (10 Records)
List<SObject> airports = new List<SObject>();
String[] iata = new String[]{'DEL','BOM','BLR','HYD','MAA','CCU','LHR','DXB','JFK','SIN'};
String[] cities = new String[]{'New Delhi','Mumbai','Bengaluru','Hyderabad','Chennai','Kolkata','London','Dubai','New York','Singapore'};
String[] aNames = new String[]{'Indira Gandhi Intl','Chhatrapati Shivaji Intl','Kempegowda Intl','Rajiv Gandhi Intl','Chennai Intl','Netaji Subhash Intl','Heathrow Intl','Dubai Intl','JFK Intl','Changi Intl'};

Map<String, Schema.SObjectField> aFields = gd.get('airport__c').getDescribe().fields.getMap();
for (Integer i = 0; i < 10; i++) {
    SObject a = gd.get('airport__c').newSObject();
    a.put('Name', aNames[i]);
    if (aFields.containsKey('airport_code__c')) a.put('Airport_Code__c', iata[i]);
    if (aFields.containsKey('iata_code__c')) a.put('IATA_Code__c', iata[i]);
    if (aFields.containsKey('city__c')) a.put('City__c', cities[i]);
    if (aFields.containsKey('airport_type__c')) a.put('Airport_Type__c', i < 6 ? 'Domestic' : 'International');
    if (aFields.containsKey('active__c')) a.put('Active__c', true);
    if (aFields.containsKey('status__c')) a.put('Status__c', 'Active');
    airports.add(a);
}
insert airports;

// 2. ROUTES (10 Records)
List<SObject> routes = new List<SObject>();
Map<String, Schema.SObjectField> rFields = gd.get('route__c').getDescribe().fields.getMap();
for (Integer i = 0; i < 10; i++) {
    SObject r = gd.get('route__c').newSObject();
    Id srcId = airports[i].Id;
    Id dstId = (i == 9) ? airports[0].Id : airports[i+1].Id;
    
    // Check lookup field variants
    if (rFields.containsKey('source_airport__c')) r.put('Source_Airport__c', srcId);
    else if (rFields.containsKey('source__c')) r.put('Source__c', srcId);
    else if (rFields.containsKey('origin__c')) r.put('Origin__c', srcId);

    if (rFields.containsKey('destination_airport__c')) r.put('Destination_Airport__c', dstId);
    else if (rFields.containsKey('destination__c')) r.put('Destination__c', dstId);

    if (rFields.containsKey('distance__c')) r.put('Distance__c', 1100 + (i * 200));
    if (rFields.containsKey('estimated_duration__c')) r.put('Estimated_Duration__c', 120 + (i * 15));
    if (rFields.containsKey('duration__c')) r.put('Duration__c', 120 + (i * 15));
    if (rFields.containsKey('active__c')) r.put('Active__c', true);
    if (rFields.containsKey('status__c')) r.put('Status__c', 'Active');
    routes.add(r);
}
insert routes;

// 3. AIRCRAFT (10 Records)
List<SObject> aircraftList = new List<SObject>();
Map<String, Schema.SObjectField> acFields = gd.get('aircraft__c').getDescribe().fields.getMap();
String[] models = new String[]{'Airbus A320neo','Airbus A320neo','Airbus A321neo','Airbus A321neo','Boeing 787','Boeing 787','Boeing 777','Boeing 777','Airbus A350','Airbus A350'};
for (Integer i = 0; i < 10; i++) {
    SObject ac = gd.get('aircraft__c').newSObject();
    ac.put('Name', 'VT-AI' + (100 + i));
    if (acFields.containsKey('aircraft_model__c')) ac.put('Aircraft_Model__c', models[i]);
    if (acFields.containsKey('model__c')) ac.put('Model__c', models[i]);
    if (acFields.containsKey('registration_number__c')) ac.put('Registration_Number__c', 'VT-AI' + (100 + i));
    if (acFields.containsKey('registration_no__c')) ac.put('Registration_No__c', 'VT-AI' + (100 + i));
    if (acFields.containsKey('economy_capacity__c')) ac.put('Economy_Capacity__c', 150);
    if (acFields.containsKey('economy_seats__c')) ac.put('Economy_Seats__c', 150);
    if (acFields.containsKey('business_class_capacity__c')) ac.put('Business_Class_Capacity__c', 16);
    if (acFields.containsKey('business_seats__c')) ac.put('Business_Seats__c', 16);
    if (acFields.containsKey('status__c')) ac.put('Status__c', 'Operational');
    aircraftList.add(ac);
}
insert aircraftList;

// 4. SCHEDULED FLIGHTS (10 Records)
List<SObject> flights = new List<SObject>();
Map<String, Schema.SObjectField> fFields = gd.get('flight__c').getDescribe().fields.getMap();
for (Integer i = 0; i < 10; i++) {
    SObject f = gd.get('flight__c').newSObject();
    f.put('Name', 'AI-' + (800 + i));
    if (fFields.containsKey('route__c')) f.put('Route__c', routes[i].Id);
    if (fFields.containsKey('aircraft__c')) f.put('Aircraft__c', aircraftList[i].Id);
    if (fFields.containsKey('departure_date__c')) f.put('Departure_Date__c', Date.today().addDays(i + 1));
    if (fFields.containsKey('departure_time__c')) f.put('Departure_Time__c', DateTime.now().addDays(i + 1).addHours(2));
    if (fFields.containsKey('arrival_time__c')) f.put('Arrival_Time__c', DateTime.now().addDays(i + 1).addHours(5));
    if (fFields.containsKey('flight_status__c')) f.put('Flight_Status__c', 'Scheduled');
    if (fFields.containsKey('status__c')) f.put('Status__c', 'Scheduled');
    if (fFields.containsKey('economy_price__c')) f.put('Economy_Price__c', 4500 + (i * 300));
    if (fFields.containsKey('base_fare__c')) f.put('Base_Fare__c', 4500 + (i * 300));
    if (fFields.containsKey('business_price__c')) f.put('Business_Price__c', 12000 + (i * 500));
    flights.add(f);
}
insert flights;

// 5. PASSENGER CONTACTS (10 Records)
List<Contact> contacts = new List<Contact>();
String[] fNames = new String[]{'Rajesh','Priya','Ananya','Amitabh','Sunita','Rohan','Meera','Vikram','Neha','Arjun'};
String[] lNames = new String[]{'Kumar','Sharma','Iyer','Verma','Patel','Deshmukh','Nair','Singh','Gupta','Reddy'};
for (Integer i = 0; i < 10; i++) {
    contacts.add(new Contact(
        FirstName = fNames[i],
        LastName = lNames[i],
        Email = fNames[i].toLowerCase() + '.' + lNames[i].toLowerCase() + '@airindia-sample.com',
        Phone = '+91 98200 ' + (11000 + i)
    ));
}
insert contacts;

// 6. LOYALTY MEMBERS (10 Records)
if (gd.containsKey('loyalty_member__c')) {
    List<SObject> loyaltyList = new List<SObject>();
    Map<String, Schema.SObjectField> lmFields = gd.get('loyalty_member__c').getDescribe().fields.getMap();
    String[] tiers = new String[]{'Platinum','Gold','Silver','Red (Base)','Gold','Red (Base)','Silver','Platinum','Red (Base)','Gold'};
    for (Integer i = 0; i < 10; i++) {
        SObject lm = gd.get('loyalty_member__c').newSObject();
        if (lmFields.containsKey('passenger__c')) lm.put('Passenger__c', contacts[i].Id);
        if (lmFields.containsKey('contact__c')) lm.put('Contact__c', contacts[i].Id);
        if (lmFields.containsKey('membership_tier__c')) lm.put('Membership_Tier__c', tiers[i]);
        if (lmFields.containsKey('tier__c')) lm.put('Tier__c', tiers[i]);
        if (lmFields.containsKey('points__c')) lm.put('Points__c', 5000 + (i * 10000));
        if (lmFields.containsKey('status__c')) lm.put('Status__c', 'Active');
        loyaltyList.add(lm);
    }
    insert loyaltyList;
}

// 7. FLIGHT BOOKINGS (10 Records)
List<SObject> bookings = new List<SObject>();
Map<String, Schema.SObjectField> fbFields = gd.get('flight_booking__c').getDescribe().fields.getMap();
for (Integer i = 0; i < 10; i++) {
    SObject fb = gd.get('flight_booking__c').newSObject();
    if (fbFields.containsKey('flight__c')) fb.put('Flight__c', flights[i].Id);
    if (fbFields.containsKey('passenger__c')) fb.put('Passenger__c', contacts[i].Id);
    if (fbFields.containsKey('contact__c')) fb.put('Contact__c', contacts[i].Id);
    if (fbFields.containsKey('seat_number__c')) fb.put('Seat_Number__c', (10 + i) + 'A');
    if (fbFields.containsKey('ticket_price__c')) fb.put('Ticket_Price__c', 4500 + (i * 300));
    if (fbFields.containsKey('travel_class__c')) fb.put('Travel_Class__c', 'Economy');
    if (fbFields.containsKey('class__c')) fb.put('Class__c', 'Economy');
    if (fbFields.containsKey('booking_status__c')) fb.put('Booking_Status__c', 'Confirmed');
    if (fbFields.containsKey('status__c')) fb.put('Status__c', 'Confirmed');
    bookings.add(fb);
}
insert bookings;

// 8. PAYMENTS (10 Records)
List<SObject> payments = new List<SObject>();
Map<String, Schema.SObjectField> pFields = gd.get('payment__c').getDescribe().fields.getMap();
for (Integer i = 0; i < 10; i++) {
    SObject p = gd.get('payment__c').newSObject();
    if (pFields.containsKey('booking__c')) p.put('Booking__c', bookings[i].Id);
    if (pFields.containsKey('flight_booking__c')) p.put('Flight_Booking__c', bookings[i].Id);
    if (pFields.containsKey('amount__c')) p.put('Amount__c', 4500 + (i * 300));
    if (pFields.containsKey('payment_method__c')) p.put('Payment_Method__c', 'UPI');
    if (pFields.containsKey('payment_status__c')) p.put('Payment_Status__c', 'Paid');
    if (pFields.containsKey('status__c')) p.put('Status__c', 'Paid');
    if (pFields.containsKey('transaction_id__c')) p.put('Transaction_ID__c', 'TXN-' + (2000 + i));
    payments.add(p);
}
insert payments;

// 9. INTEGRATION LOGS (10 Records)
List<SObject> logs = new List<SObject>();
Map<String, Schema.SObjectField> lFields = gd.get('integration_log__c').getDescribe().fields.getMap();
for (Integer i = 0; i < 10; i++) {
    SObject l = gd.get('integration_log__c').newSObject();
    if (lFields.containsKey('endpoint_url__c')) l.put('Endpoint_URL__c', 'callout:Air_India_Radar/v1/telemetry?flight=AI-' + (800 + i));
    if (lFields.containsKey('http_method__c')) l.put('HTTP_Method__c', 'GET');
    if (lFields.containsKey('status_code__c')) l.put('Status_Code__c', 200);
    if (lFields.containsKey('status__c')) l.put('Status__c', 'Success');
    if (lFields.containsKey('error_message__c')) l.put('Error_Message__c', 'Telemetry sync verified OK');
    logs.add(l);
}
insert logs;

System.debug('>>> SUCCESS: 10 sample records dynamically created across all objects without schema errors!');