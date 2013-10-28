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

@property (nonatomic,weak,readonly) BSSpeechTimerDisplayWindowController* speechTimerDisplayWindowController;
@property (nonatomic,weak,readonly) BSSpeechTimerControlWindowController* speechTimerControlWindowController;
@property (nonatomic,weak,readonly) BSSpeechHistoryListWindowControllerOSX* speechHistoryListWindowController;
@property (nonatomic,weak,readonly) BSSpeechConfigWindowControllerOSX* speechConfigViewController;

-(IBAction)showTimerControlsWindow:(id)sender;
-(IBAction)showTimerDisplayWindow:(id)sender;
-(IBAction)showSpeechHistoryWindow:(id)sender;
-(IBAction)showSpeechTypesWindow:(id)sender;

#endif //!TARGET_OS_IPHONE



@end

extern NSString* const BSSpeechTimerDocumentCommonUbiquityContainerIdentifier;


