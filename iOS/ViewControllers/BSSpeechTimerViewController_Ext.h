//
//  BSSpeechTimerViewController_Ext.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 29-07-13.
//
//

#import "BSSpeechTimerViewControllerIOS.h"

/**
 View Controller for external displays (e.g. TV Out / Overhead projection.
 */
@interface BSSpeechTimerViewController_Ext : BSSpeechTimerViewControllerIOS

@property (nonatomic,strong) UILabel* oratorNameLabel;
@property (nonatomic,strong) UILabel* speechTypeLabel;

@end
