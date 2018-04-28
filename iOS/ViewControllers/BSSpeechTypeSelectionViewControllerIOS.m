//
//  BSSpeechTypeSelectionViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18-07-13.
//
//
#import <Contacts/Contacts.h>

#import "FoundationAdditions.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechTimerLogic.h"
#import "BSSpeechConfigLogic.h"
#import "SpeechTimerConstants.h"
#import "BSSpeechTimerDataController.h"
#import "BSSpeechType.h"


#import "BSSpeechTypeSelectionViewControllerIOS.h"

@interface BSSpeechTypeSelectionViewControllerIOS ()<UIPickerViewDataSource,UIPickerViewDelegate,UITableViewDataSource,UITableViewDelegate,UITextFieldDelegate>

@property (nonatomic,readonly) NSArray* speechTypeList;
@property (nonatomic) CNContactStore* addressBook;
@property (weak, nonatomic) UITextField* oratorNameTextField;

@property (weak, nonatomic) UITableView *oratorNameSelectionTableView;

@property (nonatomic,strong) NSArray<CNContact *> * oratorNameLookup;

@property (nonatomic) BOOL requestingAddressBookAuth;

@property (nonatomic,readwrite) BOOL selectedSpeechTypeChanged;
@property (nonatomic,readwrite) BOOL selectedOratorNameChanged;

@end

static const CNContactFormatterStyle kContactDisplayStyle = CNContactFormatterStyleFullName;

@implementation BSSpeechTypeSelectionViewControllerIOS {
    NSString* _previousOratorText;
    NSString* _originalOratorText;
}

-(void) updateLookup
{
    if (self.requestingAddressBookAuth) {
        return;
    }
    NSString* searchString = [self.oratorNameTextField.text copy];
    if (!searchString) {
        return;
    }

    CNContactStore* addressBook = self.addressBook;
    if (!addressBook) {
        addressBook = [CNContactStore new];
    }
    
    void (^performLookup)(void) = ^{
        DDLogDebug(@"Searching for: %@",searchString);
        if (addressBook) {
            
            dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INTERACTIVE, 0), ^{
                NSArray* keysToFetch = @[[CNContactFormatter descriptorForRequiredKeysForStyle:kContactDisplayStyle], CNContactEmailAddressesKey];
                NSPredicate* contactPredicate = [CNContact predicateForContactsMatchingName:searchString];
                NSError* addressBookError = nil;
                NSArray<CNContact *> * people = [addressBook unifiedContactsMatchingPredicate:contactPredicate keysToFetch:keysToFetch error:&addressBookError];
                DDLogDebug(@"Searched for: '%@' found %d records",searchString,(int) people.count);

                dispatch_async(dispatch_get_main_queue(), ^{
                    if (people.count > 0) {
                        self.addressBook = addressBook;
                        self.oratorNameLookup = people;
                        [self.oratorNameSelectionTableView reloadData];
                    }
                });
            });
        }
    };
    
    CNAuthorizationStatus status = [CNContactStore authorizationStatusForEntityType:CNEntityTypeContacts];
    if (status == CNAuthorizationStatusNotDetermined) {
        self.requestingAddressBookAuth = YES;
        [addressBook requestAccessForEntityType:CNEntityTypeContacts completionHandler:^(BOOL granted, NSError * _Nullable addressBookError) {
            if (addressBookError) {
                DDLogWarn(@"error requesting address book: %@",addressBookError);
            }
            if (granted) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    self.requestingAddressBookAuth = NO;
                    performLookup();
                });
            } else {
                dispatch_async(dispatch_get_main_queue(), ^{
                    self.requestingAddressBookAuth = NO;
                });
            }
        }];
    } else if(status == CNAuthorizationStatusAuthorized) {
        performLookup();
    }
}

-(void) updateOratorSuggestions:(NSTimer*) timer
{
    UITextField* oratorTextField = self.oratorNameTextField;
	NSString* newText = oratorTextField.text;
	if (![_previousOratorText isEqualToString:newText]) {
        self.selectedOratorUnifiedContactIdentifier = nil;
        self.selectedOratorName = nil;
        
		if (newText.length >= 2) {
			[self updateLookup];
		}
        _previousOratorText = newText;
	}
	if (!oratorTextField.editing) {
		// no longer editing, invalidate timer
		[timer invalidate];
	}
}

-(void) updateSpeechTypePickerSelectionAnimated:(BOOL) animated
{
    BSSpeechType* selectedSpeechType = self.selectedSpeechType;
    if (selectedSpeechType) {
        NSUInteger index = [self.speechTypeList indexOfObject:selectedSpeechType];
        if (index != NSNotFound) {
            [self.speechTypePicker selectRow:index inComponent:0 animated:NO];
        }
    }
}

#pragma mark Notification Handlers

-(void) reloadSpeechTypes:(NSNotification*) notification
{
    _speechTypeList = nil;
    [self.speechTypePicker reloadAllComponents];
}

-(void) documentAvailable:(NSNotification*) notification
{
    BSSpeechTimerDataController* ctrl = notification.object;
    self.speechTimerLogic = ctrl.speechTimerLogic;
}


#pragma mark UIViewController

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

-(void)loadView
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

    UIView* view = [UIView new];;
    if ([UIDevice currentDevice].userInterfaceIdiom == UIUserInterfaceIdiomPhone) {
        // translucent view doesn't work on iPhone - transparency only appears when the dialog is animating.
        // so we better use opaque color instead so it won't flicker.
        view.backgroundColor = params[@"defaultBackgroundColor"];
    }

    UITableView* oratorNameSelectionTableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    UIPickerView* speechTypePicker = [UIPickerView new];
    UITextField* oratorNameTextField = [UITextField new];
    
    oratorNameTextField.placeholder = NSLocalizedString(@"Orator Name",@"Search Bar");
    oratorNameTextField.keyboardType = UIKeyboardTypeNamePhonePad;
    oratorNameTextField.returnKeyType = UIReturnKeyDone;
    oratorNameTextField.clearButtonMode = UITextFieldViewModeWhileEditing;
    oratorNameTextField.delegate = self;
    
    oratorNameSelectionTableView.delegate = self;
    oratorNameSelectionTableView.dataSource = self;
    
    speechTypePicker.delegate = self;
    speechTypePicker.dataSource = self;
    
    [view addSubview:speechTypePicker];
    [view addSubview:oratorNameTextField];
    [view addSubview:oratorNameSelectionTableView];

    self.view = view;
    self.speechTypePicker = speechTypePicker;
    self.oratorNameSelectionTableView = oratorNameSelectionTableView;
    self.oratorNameTextField = oratorNameTextField;
    
    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,oratorNameSelectionTableView,oratorNameTextField,speechTypePicker);
    [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, UIView* obj, BOOL *stop) {
        if (view != obj && [obj isKindOfClass:[UIView class]]) {
            obj.translatesAutoresizingMaskIntoConstraints = NO;
        }
    }];
    
    [oratorNameSelectionTableView setContentHuggingPriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisVertical];
    [oratorNameTextField setContentHuggingPriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisVertical];
    
    NSDictionary* layoutMetrics = [params layoutMetrics];

    // horizontal constraints
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[oratorNameSelectionTableView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-textFieldLeftMarginMetric-[oratorNameTextField]-textFieldRightMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[speechTypePicker]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    // vertical
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[oratorNameSelectionTableView]-defaultVerticalGapMetric@defaultVerticalGapPriority-[oratorNameTextField]-separatorVerticalGapMetric@separatorVerticalGapPriority-[speechTypePicker]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    if ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPhone) {
        // add some spacing below the nav bar on phones.
        UIEdgeInsets oratorNameInset = oratorNameSelectionTableView.contentInset;
        oratorNameInset.top = 64;
        oratorNameSelectionTableView.contentInset = oratorNameInset;
    }
}


- (void)viewDidLoad
{
    [super viewDidLoad];
    [self updateSpeechTypePickerSelectionAnimated:NO];
	// Do any additional setup after loading the view.
    
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(reloadSpeechTypes:) name:BSSpeechConfigLogicReloadSpeechTypesNotification object:nil];
    [nc addObserver:self selector:@selector(documentAvailable:) name:BSSpeechTimerDataAvailableNotification object:nil];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    NSString* selectedOratorName = [self.selectedOratorName copy];
    self.oratorNameTextField.text = selectedOratorName;
    _originalOratorText = selectedOratorName;

    UIPickerView* speechTypePicker = self.speechTypePicker;
    [speechTypePicker reloadAllComponents];
    
    if (!self.selectedSpeechType) {
        NSInteger selectedRow = [speechTypePicker selectedRowInComponent:0];
        NSArray* speechTypeList = self.speechTypeList;
        if (selectedRow >= 0 && selectedRow < speechTypeList.count) {
            self.selectedSpeechType = speechTypeList[selectedRow];
        }
        self.selectedSpeechTypeChanged = YES;
    }

    [self updateSpeechTypePickerSelectionAnimated:animated];
    DDLogDebug(@"object context: %@",self.speechTimerLogic.managedObjectContext);
}

-(void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
    NSString* oratorName = self.oratorNameTextField.text;
    if (oratorName) {
        self.selectedOratorName = oratorName;
    }
}

#pragma mark NSObject


+(instancetype) new
{
    BSSpeechTypeSelectionViewControllerIOS* ctrl = [[self alloc] initWithNibName:@"BSSpeechTypeSelectionViewControllerIOS" bundle:nil];
    ctrl.restorationClass = self;
    ctrl.restorationIdentifier = NSStringFromClass(self);
    return ctrl;
}

-(void)dealloc
{
    self.addressBook = NULL;
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark Property Access

@synthesize speechTypeList = _speechTypeList;

-(NSArray *)speechTypeList
{
    if (!_speechTypeList) {
        NSArray* lst = [BSSpeechType listInManagedObjectContext:self.speechTimerLogic.managedObjectContext];
        if (lst.count > 0) {
            _speechTypeList = lst;
        }
    }
    return _speechTypeList;
}

#pragma mark PropertyAccess

@synthesize addressBook = _addressBook;

#pragma mark UIPickerViewDataSource

- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView
{
    return 1;
}

- (NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component
{
    return self.speechTypeList.count;
}

#pragma mark UIPickerViewDelegate

- (NSString *)pickerView:(UIPickerView *)pickerView titleForRow:(NSInteger)row forComponent:(NSInteger)component
{
    BSSpeechType* type = self.speechTypeList[row];
    return type.speechTypeName;
}

- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component
{
    BSSpeechType* type = self.speechTypeList[row];
    self.selectedSpeechType = type;
    self.selectedSpeechTypeChanged = YES;
}

#pragma mark UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.oratorNameLookup.count;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSString* const nameLookupCellID = @"nameLookupCell";
    CNContact* person = self.oratorNameLookup[indexPath.row];
    if (person) {
        NSString* displayName = [CNContactFormatter stringFromContact:person style:kContactDisplayStyle];
        NSString* email = [[[person emailAddresses] firstObject] value];
        UITableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:nameLookupCellID];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nameLookupCellID];
        }
        cell.textLabel.text = displayName;
        cell.detailTextLabel.text = email;
        return cell;
    }
    return nil;
}

#pragma mark UITableViewDelegate


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    CNContact* person = self.oratorNameLookup[indexPath.row];
    if (person) {
        // http://stackoverflow.com/a/32489978/199360
        NSString* displayName = [CNContactFormatter stringFromContact:person style:CNContactFormatterStyleFullName];

        self.oratorNameTextField.text = displayName;
        self.selectedOratorName = displayName;
        self.selectedOratorNameChanged = YES;

        // we're selecting a phonebook record.
        self.selectedOratorUnifiedContactIdentifier = [person identifier];

        // make sure the phonebook record is not cleared by [self updateOratorSuggestions:]
        _previousOratorText = displayName;
        
        [tableView deselectRowAtIndexPath:indexPath animated:YES];
        [self.oratorNameTextField resignFirstResponder];
    }
}



#pragma mark UIViewControllerRestoration


#pragma mark UITextFieldDelegate

- (void)textFieldDidBeginEditing:(UITextField *)textField
{
	if (textField == self.oratorNameTextField) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
		NSTimer* updateTimer = [NSTimer scheduledTimerWithTimeInterval:[params[@"oratorNameCompletionDelayInterval"] doubleValue] target:self selector:@selector(updateOratorSuggestions:) userInfo:nil repeats:YES];
        if ([updateTimer respondsToSelector:@selector(setTolerance:)]) {
            [updateTimer setTolerance:[params[@"oratorNameCompletionDelayToleranceInterval"] doubleValue]];
        }
	}
}


- (void)textFieldDidEndEditing:(UITextField *)textField
{
	if (textField == self.oratorNameTextField) {
        NSString* selectedOratorName = textField.text;
        self.selectedOratorName = selectedOratorName;
        if (![selectedOratorName isEqual:_originalOratorText]) {
            self.selectedOratorNameChanged = YES;
        }
	}
}


- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
	if (textField == self.oratorNameTextField) {
		[textField resignFirstResponder];
	}
	return YES;
}

@end
