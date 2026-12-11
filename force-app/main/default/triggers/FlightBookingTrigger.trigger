trigger FlightBookingTrigger on Flight_Booking__c (before insert, before update, after insert, after update, after delete) {
    new FlightBookingTriggerHandler().run();
}