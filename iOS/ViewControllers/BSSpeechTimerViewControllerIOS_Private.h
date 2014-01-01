//
//  BSSpeechTimerViewControllerIOS_Protected.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 01-07-13.
//
//

#import "BSSpeechTimerViewControllerIOS.h"
#import "BSAdvertisingManager.h"

@interface BSSpeechTimerViewControllerIOS ()<BSAdvertisingManagerDelegate>

@property (nonatomic,strong,readonly) UIView* overlayView;

//@property (nonatomic) BOOL showingAdView;

@end
