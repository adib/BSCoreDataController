//
//  BSSpeechHistoryCellViewIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18-07-13.
//
//

#import "BSSpeechTypeCellViewIOS.h"

@interface BSSpeechHistoryCellViewIOS : BSSpeechTypeCellViewIOS

@property (nonatomic,strong) UILabel* oratorNameLabel;
@property (nonatomic,strong) UILabel* speechStartTimeLabel;
@property (nonatomic,strong) UILabel* speechDurationLabel;

+(UIFont*) speechStartTimeFont;
+(UIFont*) speechDurationFont;

+(CGFloat) estimateHeightFromTimerModel:(BSSpeechTimerModel*) timerModel;

@end
