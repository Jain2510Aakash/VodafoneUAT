@isTest
private class CustomerApprovalResultControllerTest {
	
	@isTest static void testResult() {
		ApexPages.currentPage().getParameters().put('ttl', 'test title');
		ApexPages.currentPage().getParameters().put('tp', 'test type');
		ApexPages.currentPage().getParameters().put('msg', 'test messgage');

		CustomerApprovalResultController controller = new CustomerApprovalResultController();

		System.assertEquals('test title', controller.title);
		System.assertEquals('test type', controller.resultType);
		System.assertEquals('test messgage', controller.resultMessage);
	}
	
}