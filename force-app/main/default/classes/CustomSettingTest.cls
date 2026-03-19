@isTest
private class CustomSettingTest {
	
	@testSetup 
	public static void dataSetup(){
		List<System_Settings__c> settings = new List<System_Settings__c>();

		settings.add(new System_Settings__c(Name='strTest', Value__c='strValue'));
		settings.add(new System_Settings__c(Name='intTest', Value__c='42'));

		insert settings;
	}
	
	@isTest static void testGetString() {
		String strValue = CustomSetting.getStringValue(CustomSetting.CustomSettingType.System_Settings, 'strTest');
		System.assertEquals('strValue', strValue);
	}
	
	@isTest static void testGetStringError() {
		try{
			String strValue = CustomSetting.getStringValue(null, 'strTest');
			System.assert(false); //expecting error
		}catch(CustomException ce){
			System.assertEquals('Unknown custom setting type', ce.getMessage());

		}
	}

	@isTest static void testGetStringError_2() {
		try{
			String strValue = CustomSetting.getStringValue(CustomSetting.CustomSettingType.System_Settings, null);
			System.assert(false); //expecting error
		}catch(CustomException ce){
			System.assertEquals('Custom setting name is null', ce.getMessage());
		}
	}

	@isTest static void testGetStringError_3() {
		try{
			String strValue = CustomSetting.getStringValue(CustomSetting.CustomSettingType.System_Settings, 'wrongNane');
			System.assert(false); //expecting error
		}catch(CustomException ce){
			System.assertEquals('Custom setting wrongNane does not exist', ce.getMessage());
		}
	}
	
	@isTest static void testGetInteger() {
		Integer intValue = CustomSetting.getIntegerValue(CustomSetting.CustomSettingType.System_Settings, 'intTest');
		System.assertEquals(42, intValue);
	}
	
	@isTest static void testGetIntegerError() {
		try{
			Integer intValue = CustomSetting.getIntegerValue(null, 'intTest');
			System.assert(false); //expecting error
		}catch(CustomException ce){
			System.assertEquals('Unknown custom setting type', ce.getMessage());

		}
	}
	
}