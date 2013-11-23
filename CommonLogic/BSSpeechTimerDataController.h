//
//  BSSpeechTimerDataController.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 10-11-13.
//
//


#import "BSCoreDataController.h"

// ---
#if !TARGET_OS_IPHONE
@class BSSpeechTimerDisplayWindowController;
@class BSSpeechTimerControlWindowController;
@class BSSpeechHistoryListWindowControllerOSX;
@class BSSpeechConfigWindowControllerOSX;

#endif

@class BSSpeechTimerLogic;
@class BSSpeechHistoryLogic;
@class BSSpeechConfigLogic;

// ---

@interface BSSpeechTimerDataController : BSCoreDataController
#if TARGET_OS_IPHONE
<UIStateRestoring>
#endif


#if !TARGET_OS_IPHONE



#endif // !TARGET_OS_IPHONE

@property (nonatomic,strong,readonly) BSSpeechTimerLogic* speechTimerLogic;
@property (nonatomic,strong,readonly) BSSpeechHistoryLogic* speechHistoryLogic;
@property (nonatomic,strong,readonly) BSSpeechConfigLogic* speechConfigLogic;

@end



