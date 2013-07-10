//
//  TextUtilities.m
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 04-12-12.
//  Copyright (c) 2012 Basil Salad Software. All rights reserved.
//
#import <CommonCrypto/CommonCrypto.h>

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


@end

@implementation NSMutableString(TextUtilities)

-(void) escapeForHTML
{
    [self replaceOccurrencesOfString:@"&" withString:@"&#38;" options:0 range:NSMakeRange(0,self.length)];
    [self replaceOccurrencesOfString:@"<" withString:@"&#60;" options:0 range:NSMakeRange(0,self.length)];
    [self replaceOccurrencesOfString:@">" withString:@"&#62;" options:0 range:NSMakeRange(0,self.length)];
}

@end


void BSSplitTimeInterval(NSTimeInterval time,int* hours,int* minutes,int* seconds)
{
	if (time < 0) {
		// TODO: put some assertion here.
		return;
	}
	int hrs=0,mins=0,secs=0;
	
	hrs = (int) floor(time / (60 * 60));
	time -= hrs * (60*60);
	
	mins = (int)floor(time/60);
	time -= mins * 60;
	
	secs = (int) floor(time);
	
	
	if (hours) {
		*hours =  (int) hrs;
	}
	if (minutes) {
		*minutes = (int) mins;
	}
	if (seconds) {
		*seconds = (int) secs;
	}
}
