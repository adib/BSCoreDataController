//
//  NSError+BasilSaladCommons.h
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 29-08-12.
//  Copyright (c) 2012 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>


enum  {
	// error while loading feed from network.
	
	// Foundation addition errors start at 0x100
	BSMalformedURLStringError = 0x101,
	
	// AppKit & UIKit Addition errors start at 0x200
	BSAppSupportFolderError = 0x201,
	
	BSUnhandledExceptionError = 0x102,
    
	// Core Data Addition errors start at 0x300
	BSNoPersistentStoreCoordinatorError	=	0x301,
	
	// Own errors start at 0x1000
	BSOperationError	= 0x1001,
	BSProcessLaunchError = 0x1002,
	BSProcessReturnError = 0x1003,
    BSInvalidCredentialsError = 0x1004,
	
	// I/O errors start at 0x1100
	
	BSFileExistsError = 0x1101,
	BSFileWriteError = 0x1102,
	BSFileMissingError = 0x1103,
	
	
	
	// Application level errors start at 0x2000
	BSBetaVersionExpiredError = 0x2001
	
};

// ---

extern NSString* const BSCommonsErrorDomain;
extern NSString* const BSUnderlyingExceptionErrorKey;
extern NSString* const BSCallstackSymbolsErrorKey;

#if !TARGET_OS_IPHONE
extern NSString* const BSProcessTerminationStatusErrorKey;
#endif // !TARGET_OS_IPHONE

// ---


@interface NSError (BasilSaladCommons)

+(NSError*) errorWithURLString:(NSString*) urlString;

+(NSError*) errorWithBetaVersionExpiryDate:(NSDate*) expiryDate;

@end
