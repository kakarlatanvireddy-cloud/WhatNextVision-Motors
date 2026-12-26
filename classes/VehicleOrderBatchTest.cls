@isTest
private class VehicleOrderBatchTest {

    @testSetup
    static void setupData() {
        Vehicle_Dealer__c dealer = new Vehicle_Dealer__c(
            Name = 'Test Dealer',
            Dealer_Location__c = 'Hyderabad'
        );
        insert dealer;

        Vehicle_Customer__c customer = new Vehicle_Customer__c(
            Name = 'Test Customer',
            Email__c = 'test@example.com',
            Address__c = 'Hyderabad'
        );
        insert customer;

        insert new Vehicle__c(Name = 'Batch Car', Stock_Quantity__c = 5, Status__c = 'Available');
    }

    // Positive test: the batch confirms a pending order when stock is available
    @isTest
    static void testBatchConfirmsPendingOrder() {
        Vehicle__c vehicle = [SELECT Id FROM Vehicle__c LIMIT 1];
        Vehicle_Customer__c customer = [SELECT Id FROM Vehicle_Customer__c LIMIT 1];

        insert new Vehicle_Order__c(
            Name = 'Pending Order',
            Vehicle__c = vehicle.Id,
            Customer__c = customer.Id,
            Order_Date__c = Date.today(),
            Status__c = 'Pending'
        );

        Test.startTest();
        Database.executeBatch(new VehicleOrderBatch(), 50);
        Test.stopTest();

        Vehicle_Order__c order = [SELECT Status__c FROM Vehicle_Order__c WHERE Name = 'Pending Order'];
        System.assertEquals('Confirmed', order.Status__c, 'Order should be confirmed');

        Vehicle__c updated = [SELECT Stock_Quantity__c FROM Vehicle__c WHERE Id = :vehicle.Id];
        System.assert(updated.Stock_Quantity__c < 5, 'Stock should be reduced');
    }

    // Negative test: the order stays pending when there is no stock
    @isTest
    static void testBatchKeepsOrderPendingWithoutStock() {
        Vehicle__c vehicle = [SELECT Id FROM Vehicle__c LIMIT 1];
        Vehicle_Customer__c customer = [SELECT Id FROM Vehicle_Customer__c LIMIT 1];

        insert new Vehicle_Order__c(
            Name = 'Waiting Order',
            Vehicle__c = vehicle.Id,
            Customer__c = customer.Id,
            Order_Date__c = Date.today(),
            Status__c = 'Pending'
        );

        vehicle.Stock_Quantity__c = 0;
        update vehicle;

        Test.startTest();
        Database.executeBatch(new VehicleOrderBatch(), 50);
        Test.stopTest();

        Vehicle_Order__c order = [SELECT Status__c FROM Vehicle_Order__c WHERE Name = 'Waiting Order'];
        System.assertEquals('Pending', order.Status__c, 'Order should stay pending');
    }

    // Scheduler test
    @isTest
    static void testScheduler() {
        Test.startTest();
        String jobId = System.schedule('Test Vehicle Order Batch', '0 0 12 * * ?', new VehicleOrderBatchScheduler());
        Test.stopTest();

        CronTrigger ct = [SELECT Id, CronExpression FROM CronTrigger WHERE Id = :jobId];
        System.assertEquals('0 0 12 * * ?', ct.CronExpression);
    }
}