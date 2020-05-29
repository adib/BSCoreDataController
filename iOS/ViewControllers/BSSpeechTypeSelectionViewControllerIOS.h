//
//  BSSpeechTypeSelectionViewControllerIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18-07-13.
//
//

#import <UIKit/UIKit.h>

@protocol BSSpeechTypeEntity;
@class BSSpeechTimerLogic;
// ---

@interface BSSpeechTypeSelectionViewControllerIOS : UIViewController

// -- Factories

// -- properties
@property (nonatomic,weak) BSSpeechTimerLogic* speechTimerLogic;

@property (nonatomic,strong) id<BSSpeechTypeEntity> selectedSpeechType;
@property (nonatomic) NSString* selectedOratorUnifiedContactIdentifier;
@property (nonatomic,strong) NSString* selectedOratorName;

@property (nonatomic,readonly) BOOL selectedSpeechTypeChanged;
@property (nonatomic,readonly) BOOL selectedOratorNameChanged;


@property (weak, nonatomic) UIPickerView *speechTypePicker;

@end
