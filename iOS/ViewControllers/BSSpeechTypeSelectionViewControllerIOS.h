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

@interface BSSpeechTypeSelectionViewControllerIOS : UIViewController

@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;

@property (nonatomic,strong) BSSpeechType* selectedSpeechType;
@property (nonatomic) ABRecordID selectedOratorRecordID;
@property (nonatomic,strong) NSString* selectedOratorName;

@end
