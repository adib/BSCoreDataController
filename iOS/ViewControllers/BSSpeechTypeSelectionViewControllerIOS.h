//
//  BSSpeechTypeSelectionViewControllerIOS.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18-07-13.
//
//

#import <UIKit/UIKit.h>
#import <AddressBook/AddressBook.h>

@class BSSpeechType;
@class BSSpeechTimerLogic;
// ---

@interface BSSpeechTypeSelectionViewControllerIOS : UIViewController

// -- Factories

// -- properties
@property (nonatomic,weak) BSSpeechTimerLogic* speechTimerLogic;

@property (nonatomic,strong) BSSpeechType* selectedSpeechType;
@property (nonatomic) NSString* selectedOratorUnifiedContactIdentifier;
@property (nonatomic,strong) NSString* selectedOratorName;

@property (nonatomic,readonly) BOOL selectedSpeechTypeChanged;
@property (nonatomic,readonly) BOOL selectedOratorNameChanged;


@property (weak, nonatomic) UIPickerView *speechTypePicker;

@end
