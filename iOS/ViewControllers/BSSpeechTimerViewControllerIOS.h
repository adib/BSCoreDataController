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

-(BSSpeechTypeSelectionViewControllerIOS*) newSpeechTypeSelectionViewController;

-(void) selectSpeechType:(id) sender;
-(void) selectSpeechTypeDone:(id) sender;
-(void) greenButtonPressed:(id) sender;
-(void) redButtonPressed:(id) sender;

-(void) updateSpeechTypeSelection;

-(void) updateButtonTexts:(NSNotification*) notification;

@end
