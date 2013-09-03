//
//  NSError+BasilSaladCommons.m
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 29-08-12.
//  Copyright (c) 2012 Basil Salad Software. All rights reserved.
//


#if !__has_feature(objc_arc)
#error Need automatic reference counting to compile this.
#endif

#import "NSError+BasilSaladCommons.h"

NSString* const BSCommonsErrorDomain = @"com.basilsalad.Commons.ErrorDomain";
NSString* const BSUnderlyingExceptionErrorKey = @"com.basilsalad.commons.ErrorDomain.BSUnderlyingExceptionErrorKey";
NSString* const BSCallstackSymbolsErrorKey = @"com.basilsalad.commons.ErrorDomain.BSCallstackSymbolsErrorKey";

#if !TARGET_OS_IPHONE
NSString* const BSProcessTerminationStatusErrorKey = @"com.basilsalad.commons.ErrorDomain.BSProcessTerminationStatusErrorKey";
#endif // !TARGET_OS_IPHONE

@implementation NSError (BasilSaladCommons)


+(NSError*) errorWithURLString:(NSString*) urlString {
	NSString* localizedDescription = nil;
	NSMutableDictionary* userInfo = [NSMutableDictionary dictionaryWithCapacity:7];
    
	if (!urlString || [[urlString stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] length] == 0) {
		localizedDescription =  NSLocalizedString(@"URL is empty.",@"Malformed URL error description.");
	} else {
		localizedDescription = [NSString localizedStringWithFormat:@"Invalid URL <%@>.",urlString];
		[userInfo setObject:urlString forKey:@"NSString"];
	}
	[userInfo setObject:localizedDescription forKey:NSLocalizedDescriptionKey];
	[userInfo setObject:NSLocalizedString(@"Please ensure that the URL (Internet address) you have specified is valid.",
										  @"Malformed URL error recovery description.")
				 forKey:NSLocalizedRecoverySuggestionErrorKey];
	NSError* appError = [self errorWithDomain:BSCommonsErrorDomain
                                         code:BSMalformedURLStringError
                                     userInfo:userInfo];
	return appError;
}


+(NSError*) errorWithBetaVersionExpiryDate:(NSDate*) expiryDate {
#ifdef BETA_VERSION
	NSMutableDictionary* userInfo = [NSMutableDictionary dictionaryWithCapacity:7];
	NSString* localizedDescription = nil;
	if (expiryDate) {
		localizedDescription = [NSString localizedStringWithFormat:@"This beta version have expired at %@",expiryDate];
		[userInfo setObject:expiryDate forKey:@"NSDate"];
	} else {
		localizedDescription = NSLocalizedString(@"This beta version have expired.",@"Beta version expiry notice");
	}
    
	[userInfo setObject:localizedDescription forKey:NSLocalizedDescriptionKey];
	[userInfo setObject:NSLocalizedString(@"Please download a more recent beta version or upgrade to the latest release of this application.",
										  @"Beta version expiry error recovery suggestion.")
				 forKey:NSLocalizedRecoverySuggestionErrorKey];
	[userInfo setObject:NSLocalizedString(@"Beta version expired.",
										  @"Beta version expiry error failure reason.")
				 forKey:NSLocalizedFailureReasonErrorKey];
	
	NSError* appError = [self errorWithDomain:BSCommonsErrorDomain
										 code:BSBetaVersionExpiredError
									 userInfo:userInfo];
	return appError;
#else
	return nil;
#endif
	
}


@end
