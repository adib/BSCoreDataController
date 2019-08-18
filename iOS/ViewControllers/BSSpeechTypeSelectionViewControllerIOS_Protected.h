//
//  BSSpeechTypeSelectionViewControllerIOS_Protected.h
//  MGTemplateEngine
//
//  Created by Sasmito Adibowo on 18/8/19.
//

#ifndef BSSpeechTypeSelectionViewControllerIOS_Protected_h
#define BSSpeechTypeSelectionViewControllerIOS_Protected_h

#import "BSSpeechTypeSelectionViewControllerIOS.h"

@class CNContactStore;
@class CNContact;

@interface BSSpeechTypeSelectionViewControllerIOS ()<UIPickerViewDataSource,UIPickerViewDelegate,UITableViewDataSource,UITableViewDelegate,UITextFieldDelegate>

@property (nonatomic,readonly) NSArray* speechTypeList;
@property (nonatomic) CNContactStore* addressBook;
@property (weak, nonatomic) UITextField* oratorNameTextField;

@property (weak, nonatomic) UITableView *oratorNameSelectionTableView;

@property (nonatomic,strong) NSArray<CNContact *> * oratorNameLookup;

@property (nonatomic) BOOL requestingAddressBookAuth;

@property (nonatomic,readwrite) BOOL selectedSpeechTypeChanged;
@property (nonatomic,readwrite) BOOL selectedOratorNameChanged;

-(void) configureLayoutConstraints;
@end


#endif /* BSSpeechTypeSelectionViewControllerIOS_Protected_h */
