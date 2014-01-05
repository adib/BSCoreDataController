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
// ---

@protocol BSSpeechTimerViewControllerDelegate <NSObject>


-(BSSpeechHistoryListViewControllerIOS*) speechHistoryListViewController;
-(BSSpeechConfigViewControllerIOS*) speechConfigViewController;
-(BSSettingsViewControllerIOS*) settingsViewController;

@end

// ---

@interface BSSpeechTimerViewControllerIOS : UIViewController

-(UIButton*) newButton;
-(UILabel*) newTimerIndicatorLabel;

// ---
@property (nonatomic,strong) UILabel* timerIndicatorGreenLabel;
@property (nonatomic,strong) UILabel* timerIndicatorYellowLabel;
@property (nonatomic,strong) UILabel* timerIndicatorRedLabel;

@property (nonatomic,strong) BSTimeIntervalView* timeIntervalView;

@property (nonatomic,strong) UIProgressView* timerProgressView;
@property (nonatomic,strong) UILabel* timerProgressStopLabel;

@property (nonatomic,strong) UIButton* speechTypeSelectionButton;
@property (nonatomic,strong) UIButton* startButton;
@property (nonatomic,strong) UIButton* stopButton;

@property (nonatomic,strong) UIButton* flagTriggerButton;

@property (nonatomic,strong) BSSpeechTypeSelectionViewControllerIOS* speechTypeSelectionViewController;

@property (nonatomic,strong) UIView* containerView;

@property (nonatomic,weak) id<BSSpeechTimerViewControllerDelegate> delegate;

-(BSSpeechTypeSelectionViewControllerIOS*) newSpeechTypeSelectionViewController;

-(void) selectSpeechType:(id) sender;
-(void) selectSpeechTypeDone:(id) sender;
-(void) greenButtonPressed:(id) sender;
-(void) redButtonPressed:(id) sender;

-(void) updateSpeechTypeSelection;

-(void) updateButtonTexts:(NSNotification*) notification;

@property (nonatomic,weak) BSSpeechTimerLogic* speechTimerLogic;


@end
