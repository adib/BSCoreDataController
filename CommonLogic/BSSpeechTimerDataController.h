//
//  BSSpeechTimerDataController.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 10-11-13.
//
//

#import "SynthesizeSingleton.h"

#import "BSCoreDataController.h"

// ---
#if !TARGET_OS_IPHONE
@class BSSpeechTimerDisplayWindowController;
@class BSSpeechTimerControlWindowController;
@class BSSpeechHistoryListWindowControllerOSX;
@class BSSpeechConfigWindowControllerOSX;

#endif

// ---

@interface BSSpeechTimerDataController : BSCoreDataController


#if !TARGET_OS_IPHONE

@property (nonatomic,strong,readonly) BSSpeechTimerDisplayWindowController* speechTimerDisplayWindowController;
@property (nonatomic,strong,readonly) BSSpeechTimerControlWindowController* speechTimerControlWindowController;
@property (nonatomic,strong,readonly) BSSpeechHistoryListWindowControllerOSX* speechHistoryListWindowController;
@property (nonatomic,strong,readonly) BSSpeechConfigWindowControllerOSX* speechConfigWindowController;

-(IBAction)showTimerControlsWindow:(id)sender;
-(IBAction)showTimerDisplayWindow:(id)sender;
-(IBAction)showSpeechHistoryWindow:(id)sender;
-(IBAction)showSpeechTypesWindow:(id)sender;

-(void)makeWindowControllers;

#endif // !TARGET_OS_IPHONE
@end

DECLARE_SIMPLE_SINGLETON_FOR_CLASS(BSSpeechTimerDataController)