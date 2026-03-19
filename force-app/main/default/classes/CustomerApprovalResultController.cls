public class CustomerApprovalResultController {
	
	public String title {
		get{
			return ApexPages.currentPage().getParameters().get('ttl');
		}
	}
	public String resultType {
		get{
			return ApexPages.currentPage().getParameters().get('tp');
		}
	}
	public String resultMessage {
		get{
			return ApexPages.currentPage().getParameters().get('msg');
		}
	}
}