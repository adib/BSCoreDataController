//
//  BSSpeechTimerDocumentIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 07-07-13.
//
//
#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#else
#import <Cocoa/Cocoa.h>
#import "BSManagedDocument.h"
#endif


#if TARGET_OS_MAC && !TARGET_OS_IPHONE
#endif

@interface BSSpeechTimerDocument :
#if TARGET_OS_IPHONE
UIManagedDocument
#else
BSManagedDocument
#endif

-(void) prepopulate;

+(NSString*) defaultFileName;
@end
