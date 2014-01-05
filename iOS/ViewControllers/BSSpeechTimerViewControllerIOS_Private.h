//
//  BSSpeechTimerViewControllerIOS_Protected.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 01-07-13.
//
//

#import "BSSpeechTimerViewControllerIOS.h"
#import "BSAdvertisingManager.h"

@class BSOverlayView;

@interface BSSpeechTimerViewControllerIOS ()<BSAdvertisingManagerDelegate>

@property (nonatomic,strong,readonly) BSOverlayView* overlayView;

//@property (nonatomic) BOOL showingAdView;

@end
