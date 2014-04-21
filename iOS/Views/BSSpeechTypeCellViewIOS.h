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

@property (nonatomic,strong) UILabel* speechTypeLabel;
;
@property (nonatomic,strong) UILabel* greenTimeLabel;
@property (nonatomic,strong) UILabel* yellowTimeLabel;
@property (nonatomic,strong) UILabel* redTimeLabel;


-(void) populateFromTimerModel:(BSSpeechTimerModel*) timerModel;

-(void) setupContentView;


+(CGFloat) defaultHeight;

-(UILabel*) newLabel;
-(UILabel*) newTimerLabel;

+(UIFont*) speechTypeFont;
+(UIFont*) timerLabelFont;

-(void) contentSizeCategoryDidChange:(NSNotification*) notification;

@end
