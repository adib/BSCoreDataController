//
//  BSSpeechTimeMarkCellIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 13-07-13.
//
//

#import <UIKit/UIKit.h>

@interface BSSpeechTimeMarkCellIOS : UITableViewCell

@property (nonatomic,weak) UILabel* timerIndicatorGreenLabel;
@property (nonatomic,weak) UILabel* timerIndicatorYellowLabel;
@property (nonatomic,weak) UILabel* timerIndicatorRedLabel;
@property (nonatomic,weak) UILabel* timerNumericDisplayLabel;

+(CGFloat)defaultHeight;
@end
