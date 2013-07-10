//
//  BSSpeechTypeCellViewIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 08-07-13.
//
//

#import <UIKit/UIKit.h>

// ---
@class BSSpeechTimerModel;

//---

@interface BSSpeechTypeCellViewIOS : UITableViewCell

@property (nonatomic,weak) UILabel* speechTypeLabel;
;
@property (nonatomic,weak) UILabel* greenTimeLabel;
@property (nonatomic,weak) UILabel* yellowTimeLabel;
@property (nonatomic,weak) UILabel* redTimeLabel;


-(void) populateFromTimerModel:(BSSpeechTimerModel*) timerModel;

@end
