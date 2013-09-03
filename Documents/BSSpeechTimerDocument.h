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

#if !TARGET_OS_IPHONE
@class BSSpeechTimerDisplayWindowController;
@class BSSpeechTimerControlWindowController;
@class BSSpeechHistoryListWindowControllerOSX;
@class BSSpeechConfigWindowControllerOSX;
#endif


@interface BSSpeechTimerDocument :
#if TARGET_OS_IPHONE
UIManagedDocument
#else
BSManagedDocument
#endif

-(void) prepopulate;

+(NSString*) defaultFileName;

#if !TARGET_OS_IPHONE

@property (nonatomic,weak) BSSpeechTimerDisplayWindowController* speechTimerDisplayWindowController;
@property (nonatomic,weak) BSSpeechTimerControlWindowController* speechTimerControlWindowController;
@property (nonatomic,weak) BSSpeechHistoryListWindowControllerOSX* speechHistoryListWindowController;
@property (nonatomic,weak) BSSpeechConfigWindowControllerOSX* speechConfigViewController;

#endif //!TARGET_OS_IPHONE

@end
