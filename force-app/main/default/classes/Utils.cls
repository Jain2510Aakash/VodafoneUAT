public with sharing class Utils {
	
	public static String formatDate(Date dte, String format){
		Datetime dt = Datetime.newInstance(dte.year(), dte.month(), dte.day());
		return dt.format(format);
	}

	public static Date convertDateTimeToDate(Datetime dt){
		if(dt==null){
			return null;
		}
		
		return Date.newInstance(dt.year(), dt.month(), dt.day());
	}

	private static String kHexChars = '0123456789abcdefABCDEF';
	public static String GUID(){
		String returnValue = '';
		Integer nextByte = 0;
		for(Integer i=0; i<16; i++){
			if (i==4||i==6||i==8| i==10) {returnValue += '-';}
			nextByte = (Math.round(Math.random() * 255)-128) & 255;
			if (i==6) {
				nextByte = nextByte & 15;
				nextByte = nextByte | (4 << 4);
			}
			if (i==8) {
				nextByte = nextByte & 63;
				nextByte = nextByte | 128;
			}
			returnValue += getCharAtIndex(kHexChars, nextByte >> 4);
			returnValue += getCharAtIndex(kHexChars, nextByte & 15);
		}
		return returnValue;
	}

	public static String getCharAtIndex(String str, Integer index) {
		// can't use null or empty, it may intentionally be a leading or tailing space
		if (str==null||str.length()<=0||index==str.length()){return null;}
		return str.substring(index, index+1);
	}
}