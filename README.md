WhatsNext Vision Motors (Salesforce CRM)

A Salesforce CRM for managing vehicles, dealers, customers, orders, test drives and service requests.

Features:
Auto dealer lookup: a record-triggered flow looks up the dealer matching the customer's location for a new pending order.
Stock validation: an Apex trigger blocks orders when vehicle stock is zero.
Pending order processing: a scheduled batch job confirms pending orders when stock is available.
Test drive reminders: a flow emails the customer one day before the test drive.
Data model
Vehicle__c: Vehicle details and stock
Vehicle_Dealer__c: Authorized dealers
Vehicle_Customer__c: Customer details
Vehicle_Order__c: Vehicle orders
Vehicle_Test_Drive__c: Test drive bookings
Vehicle_Service_Request__c: Servicing requests

The objects are linked by lookup relationships.

Automation and Apex:
Auto Assign Dealer (Record-triggered flow): Finds a dealer by location
Test Drive Reminder (Flow with scheduled path): Sends the reminder email
VehicleOrderTrigger (Apex trigger): Calls the handler
VehicleOrderTriggerHandler (Apex class): Validates and updates stock
VehicleOrderBatch (Batch Apex): Confirms pending orders
VehicleOrderBatchScheduler (Schedulable Apex): Runs the batch with size 50

Setup:
Use a Salesforce Developer Edition org.
Create the custom objects, fields, tabs and the WhatNext Vision Motors Lightning app.
Add the Apex classes and trigger.
Create and activate both flows.
Schedule the batch job from Execute Anonymous (runs daily at 12:00 PM):
apex
String cronExp = '0 0 12 * * ?';
System.schedule('Daily Vehicle Order Processing', cronExp, new VehicleOrderBatchScheduler());

Testing:
Apex tests: 6 of 6 methods passed, with 100% code coverage.

Known limitations:

Orders cannot be created for out-of-stock vehicles, even as Pending.
Each update to a Confirmed order reduces stock again.
Confirming two orders for the same vehicle together causes a duplicate Id error.
Future scope
Dealer lookup field on Vehicle Order
Chatbot for customer queries
Predictive scoring of likely buyers
Customer portal or mobile app
Payment and SMS or WhatsApp integration
