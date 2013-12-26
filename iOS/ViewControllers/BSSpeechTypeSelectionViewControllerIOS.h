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
// ---

@interface BSSpeechTypeSelectionViewControllerIOS : UIViewController

// -- Factories

// -- properties
@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;

@property (nonatomic,strong) BSSpeechType* selectedSpeechType;
@property (nonatomic) ABRecordID selectedOratorRecordID;
@property (nonatomic,strong) NSString* selectedOratorName;

@property (nonatomic,readonly) BOOL selectedSpeechTypeChanged;
@property (nonatomic,readonly) BOOL selectedOratorNameChanged;

@end
