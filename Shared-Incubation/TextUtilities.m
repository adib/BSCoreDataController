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

