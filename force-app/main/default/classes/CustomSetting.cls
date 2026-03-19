public class CustomSetting {

	public enum CustomSettingType {System_Settings}
	
	private static Map<String, System_Settings__c> systemSettings;

	public static String getStringValue(CustomSetting.CustomSettingType customSettingType, String customSettingName){
		if(CustomSetting.CustomSettingType.System_Settings.equals(customSettingType)){
			return getSystemSettingValue(customSettingName);
		}else{
			throw new CustomException('Unknown custom setting type');
		}
	}

	public static Integer getIntegerValue(CustomSetting.CustomSettingType customSettingType, String customSettingName){
		if(CustomSetting.CustomSettingType.System_Settings.equals(customSettingType)){
			return Integer.valueOf(getSystemSettingValue(customSettingName));
		}else{
			throw new CustomException('Unknown custom setting type');
		}
	}

	private static String getSystemSettingValue(String name){
		if(String.isBlank(name)){
			throw new CustomException('Custom setting name is null');
		}
		if(systemSettings == null){
			systemSettings = System_Settings__c.getAll();
		}
		if(!systemSettings.containsKey(name)){
			throw new CustomException('Custom setting '+name+' does not exist');
		}
		return systemSettings.get(name).Value__c;
	}
}