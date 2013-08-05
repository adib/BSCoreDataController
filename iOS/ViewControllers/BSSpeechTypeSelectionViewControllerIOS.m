//
//  BSSpeechTypeSelectionViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18-07-13.
//
//

#import "FoundationAdditions.h"
#import "BSUserInterfaceDefaults.h"

#import "BSSpeechType.h"

#import "BSSpeechTypeSelectionViewControllerIOS.h"

@interface BSSpeechTypeSelectionViewControllerIOS ()<UIPickerViewDataSource,UIPickerViewDelegate,UITableViewDataSource,UITableViewDelegate,UITextFieldDelegate>
@property (weak, nonatomic) UIPickerView *speechTypePicker;
@property (weak, nonatomic) UITableView *oratorNameSelectionTableView;
@property (weak, nonatomic) UITextField* oratorNameTextField;

@property (nonatomic,readonly) NSArray* speechTypeList;
@property (nonatomic,strong) NSArray* oratorNameLookup;
@property (nonatomic,readonly) ABAddressBookRef addressBook;

@end

@implementation BSSpeechTypeSelectionViewControllerIOS {
    NSString* _previousOratorText;
}

-(void) updateLookup
{
    // looks like this doesn't work yet for iOS 7. Even getting a list of all people doesn't return anything
	NSString* searchString = [NSString stringWithFormat:@"*%@*",self.oratorNameTextField.text];
    //NSString* searchString = [self.oratorNameTextField.text copy];

    BSDebugLog(@"Searching for: %@",searchString);

    // looks like this doesn't work in the Simulator for iOS 7
    [[NSOperationQueue defaultInstance] addOperationWithBlock:^{
        CFErrorRef addressBookError = NULL;
        CFTypeRef addressBook = ABAddressBookCreateWithOptions(NULL,&addressBookError);
        //CFTypeRef addressBook = ABAddressBookCreate();
        
        if (addressBookError) {
            BSDebugLog(@"Address book error: %@",(__bridge id) addressBookError);
        }
        if (addressBook) {

            //NSArray* people = CFBridgingRelease(ABAddressBookCopyPeopleWithName(addressBook,(__bridge CFStringRef) searchString));
            NSArray* people = CFBridgingRelease(ABAddressBookCopyArrayOfAllPeople(addressBook));
            BSDebugLog(@"Searched for: '%@' found %d records",searchString,people.count);
            NSMutableArray* result = [NSMutableArray arrayWithCapacity:people.count];
            for (id person in people) {
                ABRecordID recordID = ABRecordGetRecordID((__bridge CFTypeRef)person);
                if (recordID != kABRecordInvalidID) {
                    [result addObject:@(recordID)];
                }
            }
            
            CFRelease(addressBook);
            [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                if (result.count > 0) {
                    self.oratorNameLookup = result;
                    [self.oratorNameSelectionTableView reloadData];
                }
            }];
        }
    }];
}


-(void) updateOratorSuggestions:(NSTimer*) timer
{
    UITextField* oratorTextField = self.oratorNameTextField;
	NSString* newText = oratorTextField.text;
	if (![_previousOratorText isEqualToString:newText]) {
        self.selectedOratorRecordID = (ABRecordID) kABRecordInvalidID;
        self.selectedOratorName = nil;
        /*
		currentTimerModel.oratorPersonRecordID = kABRecordInvalidID;
		currentTimerModel.oratorEmailAddresses = nil;
         */
        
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
    UIView* view = [UIView new];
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
    
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    NSDictionary* layoutMetrics = [params layoutMetrics];

    // horizontal constraints
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[oratorNameSelectionTableView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[oratorNameTextField]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[speechTypePicker]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    // vertical
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[oratorNameSelectionTableView]-defaultVerticalGapMetric@defaultVerticalGapPriority-[oratorNameTextField]-separatorVerticalGapMetric@separatorVerticalGapPriority-[speechTypePicker]|" options:0 metrics:layoutMetrics views:viewBindings]];

}

- (void)viewDidLoad
{
    [super viewDidLoad];
    [self updateSpeechTypePickerSelectionAnimated:NO];
	// Do any additional setup after loading the view.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    [self.speechTypePicker reloadAllComponents];
    [self updateSpeechTypePickerSelectionAnimated:animated];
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
    if (_addressBook) {
        CFRelease(_addressBook); _addressBook = NULL;
    }
}

#pragma mark Property Access

@synthesize speechTypeList = _speechTypeList;

-(NSArray *)speechTypeList
{
    if (!_speechTypeList) {
        NSArray* lst = [BSSpeechType listInManagedObjectContext:self.managedObjectContext];
        if (lst.count > 0) {
            _speechTypeList = lst;
        }
    }
    return _speechTypeList;
}

@synthesize addressBook = _addressBook;

-(ABAddressBookRef)addressBook
{
    if (!_addressBook) {
        _addressBook = ABAddressBookCreateWithOptions(NULL, NULL);
    }
    return _addressBook;
}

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
}

#pragma mark UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.oratorNameLookup.count;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSString* const nameLookupCellID = @"nameLookupCell";
    NSNumber* recordID = self.oratorNameLookup[indexPath.row];
    ABRecordRef person = (ABRecordRef) ABAddressBookGetPersonWithRecordID(self.addressBook,[recordID intValue]);
    if (person) {
        NSString* displayName = CFBridgingRelease(ABRecordCopyCompositeName(person));
        UITableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:nameLookupCellID];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nameLookupCellID];
        }
        cell.textLabel.text = displayName;
        return cell;
    }
    return nil;
}

#pragma mark UITableViewDelegate


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSNumber* recordID = self.oratorNameLookup[indexPath.row];
    ABRecordRef person = (ABRecordRef) ABAddressBookGetPersonWithRecordID(self.addressBook,[recordID integerValue]);
    
    if (person) {
        NSString* displayName = CFBridgingRelease(ABRecordCopyCompositeName(person));
        self.oratorNameTextField.text = displayName;
        // we're selecting a phonebook record.
        self.selectedOratorRecordID = [recordID integerValue];

        // make sure the phonebook record is not cleared by [self updateOratorSuggestions:]
        _previousOratorText = displayName;
        
        [tableView deselectRowAtIndexPath:indexPath animated:YES];
        [self.oratorNameTextField resignFirstResponder];
    }
}



#pragma mark UIViewControllerRestoration

+ (UIViewController *) viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
    NSString* identifier = [identifierComponents lastObject];
    Class cls = NSClassFromString(identifier);
    if (cls) {
        return [cls new];
    }
    return nil;
}


#pragma mark UITextFieldDelegate

- (void)textFieldDidBeginEditing:(UITextField *)textField
{
	if (textField == self.oratorNameTextField) {
		[NSTimer scheduledTimerWithTimeInterval:2 target:self selector:@selector(updateOratorSuggestions:) userInfo:nil repeats:YES];
	}
}


- (void)textFieldDidEndEditing:(UITextField *)textField
{
	if (textField == self.oratorNameTextField) {
        self.selectedOratorName = textField.text;
		//currentTimerModel.oratorDisplayName = self.oratorNameTextField.text;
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
