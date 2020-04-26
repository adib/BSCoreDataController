//
//  BSSpeechTimerViewControllerIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 29-06-13.
//
//

#import <UIKit/UIKit.h>
// ---
@class BSTimeIntervalView;
@class BSSpeechLog;
@class BSSpeechTypeSelectionViewControllerIOS;
@class BSSpeechTimerViewControllerIOS;
@class BSSpeechHistoryListViewControllerIOS;
@class BSSpeechConfigViewControllerIOS;
@class BSSettingsViewControllerIOS;
@class BSSpeechTimerLogic;
@class BSSpeechTimerPresenterIOS;

// ---


// ---

@interface BSSpeechTimerViewControllerIOS : UIViewController

-(UIButton*) newButton;
-(UILabel*) newTimerIndicatorLabel;

// ---

@property (nonatomic,strong) BSTimeIntervalView* timeIntervalView;

@property (nonatomic,strong) UIProgressView* timerProgressView;
@property (nonatomic,strong) UILabel* timerProgressStopLabel;

@property (nonatomic,strong) UIButton* speechTypeSelectionButton;
@property (nonatomic,strong) UIButton* startButton;
@property (nonatomic,strong) UIButton* stopButton;

@property (nonatomic,strong) UIButton* flagTriggerButton;

@property (nonatomic,strong) UIView* containerView;


-(void) selectSpeechType:(id) sender;
-(void) greenButtonPressed:(id) sender;
-(void) redButtonPressed:(id) sender;

@property (nonatomic,strong) NSLayoutConstraint* topLayoutConstraint;

@property (nonatomic, strong) BSSpeechTimerPresenterIOS* presenter;

-(CGFloat) initialTopLayoutConstraintHeight;

@end
