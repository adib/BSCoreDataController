//
//  TextUtilities.m
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 04-12-12.
//  Copyright (c) 2012 Basil Salad Software. All rights reserved.
//
#import <CommonCrypto/CommonCrypto.h>

#import "FoundationAdditions.h"
#import "TextUtilities.h"


@implementation NSString (TextUtilities)

- (NSString *)stringByRemovingCharactersInSet:(NSCharacterSet*)characterSet
{
	NSScanner*			 cleanerScanner = [NSScanner scannerWithString:self];
	NSMutableString* cleanString		= [NSMutableString stringWithCapacity:[self length]];
	
	while (![cleanerScanner isAtEnd])
        {
		NSString* stringFragment = @"" ;
		if ([cleanerScanner scanUpToCharactersFromSet:characterSet intoString:&stringFragment])
			[cleanString appendString:stringFragment];
		
		[cleanerScanner scanCharactersFromSet:characterSet
								   intoString:nil];
        }
	
	return cleanString;
}


/*
 Returns an MD5-hashed hexadecimal string of the current string.
 http://stackoverflow.com/questions/652300/using-md5-hash-on-a-string-in-cocoa
 */
- (NSString *) MD5String
{
	const char *cStr = [self UTF8String];
	unsigned char result[CC_MD5_DIGEST_LENGTH];
	CC_MD5( cStr, (CC_LONG) strlen(cStr), result );
	return [NSString stringWithFormat:
			@"%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X",
			result[0], result[1], result[2], result[3],
			result[4], result[5], result[6], result[7],
			result[8], result[9], result[10], result[11],
			result[12], result[13], result[14], result[15]
			];
}

-(NSString*) stringByEscapingForHTML
{
	return [[[self stringByReplacingOccurrencesOfString:@"&" withString:@"&#38;"]
			 stringByReplacingOccurrencesOfString:@"<" withString:@"&#60;"]
			stringByReplacingOccurrencesOfString:@">" withString:@"&#62;"];
}

-(NSString*) stringByEscapingForCSV
{
    return [self stringByReplacingOccurrencesOfString:@"\"" withString:@"\"\""];
}


@end

@implementation NSMutableString(TextUtilities)

-(void) escapeForHTML
{
    [self replaceOccurrencesOfString:@"&" withString:@"&#38;" options:0 range:NSMakeRange(0,self.length)];
    [self replaceOccurrencesOfString:@"<" withString:@"&#60;" options:0 range:NSMakeRange(0,self.length)];
    [self replaceOccurrencesOfString:@">" withString:@"&#62;" options:0 range:NSMakeRange(0,self.length)];
}

@end


@implementation NSDate (JSONSupport)

+(NSDate*) dateWithFuzzyString:(NSString*) dateString
{
    if (!dateString) {
        return nil;
    }
    NSDate* result = nil;
    
#if !TARGET_OS_IPHONE
	result = [NSDate dateWithString:dateString];
	if (result) {
		return result;
	}
	result = [NSDate dateWithNaturalLanguageString:dateString];
	if (result) {
		return result;
	}
#endif
	
    // Unicode Technical Standard #35: Date Format Patterns
    // http://unicode.org/reports/tr35/tr35-10.html#Date_Format_Patterns (the page is really slow to load)
    // http://webcache.googleusercontent.com/search?q=cache:EzQS_WnAi1IJ:unicode.org/reports/tr35/tr35-10.html+cached:http://unicode.org/reports/tr35/tr35-10.html%23Date_Format_Patterns&cd=1&hl=en&ct=clnk&client=safari (alternative from google's cache).
    
    static NSString* const formats[] = {
        //Sample date: "Tue May 17 06:18:25 +0000 2011" (used by Twitter)
        @"EEE MMM dd HH:mm:ss ZZZ yyyy",
        // sample date: Tue, 8 Dec 2009 21:30:43 +0800
        @"EEE, d MMM yyyy HH:mm:ss ZZZ",
        // sample date: Friday, 1 July 2001, 11:45 AM
        @"EEEE, d MMMM yyyy, hh:mm a",
        // sample date: 05/22/2007 03:15:23 UTC  (Twitter once switched to this format)
        // http://groups.google.com/group/twitter-development-talk/browse_thread/thread/0ed59aaaff01661c/80ef61a443768587
        @"dd/MM/yyyy HH:mm:ss zzz",
        // sample date: "December 10, 2009"
        @"MMMM, dd yyyy",
        // sample date: "Dec 10, 2009"
        @"MMM, dd yyyy",
        // sample date: 10-Dec-09
        @"dd-MMM-yy",
        // sample date: 10 Dec 09
        @"dd MMM yy",
    };
    
    
    NSDateFormatter* fmt= [NSDateFormatter new];
	fmt.formatterBehavior = NSDateFormatterBehavior10_4;
	[fmt setLenient:YES];
	for (NSUInteger i=0; i<ARRAY_COUNT(formats);i++) {
        fmt.dateFormat = formats[i];
		result = [fmt dateFromString:dateString];
		if (result) {
			return result;
		}
	}
    return nil;
}

@end
