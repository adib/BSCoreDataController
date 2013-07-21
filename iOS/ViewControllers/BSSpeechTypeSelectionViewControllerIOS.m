//
//  BSSpeechTypeSelectionViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 18-07-13.
//
//
#import "FoundationAdditions.h"
#import "BSHumanInterfaceParameter.h"

#import "BSSpeechTypeSelectionViewControllerIOS.h"

@interface BSSpeechTypeSelectionViewControllerIOS ()<UIPickerViewDataSource,UIPickerViewDelegate,UITableViewDataSource,UITableViewDelegate>
@property (weak, nonatomic) UIPickerView *speechTypePicker;
@property (weak, nonatomic) UITableView *oratorNameSelectionTableView;
@property (weak, nonatomic) UITextField* oratorNameTextField;

@end

@implementation BSSpeechTypeSelectionViewControllerIOS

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
    
    BSHumanInterfaceParameter* params = [BSHumanInterfaceParameter defaultInstance];
    NSDictionary* layoutMetrics = [params layoutMetrics];

    // horizontal constraints
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[oratorNameSelectionTableView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[oratorNameTextField]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[speechTypePicker]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    // vertical
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[oratorNameSelectionTableView]-0-[oratorNameTextField]-0-[speechTypePicker]|" options:0 metrics:layoutMetrics views:viewBindings]];

}

- (void)viewDidLoad
{
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark NSObject


+(instancetype) new
{
    BSSpeechTypeSelectionViewControllerIOS* ctrl = [[self alloc] initWithNibName:@"BSSpeechTypeSelectionViewControllerIOS" bundle:nil];
    ctrl.restorationClass = self;
    ctrl.restorationIdentifier = NSStringFromClass(self);
    return ctrl;
}


#pragma mark UIPickerViewDataSource

- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView
{
    return 1;
}

- (NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component
{
    // TODO
    return 0;
}

#pragma mark UIPickerViewDelegate

- (NSString *)pickerView:(UIPickerView *)pickerView titleForRow:(NSInteger)row forComponent:(NSInteger)component
{
    return @"";
}

- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component
{
    
}

#pragma mark UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    // TODO
    return 0;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return nil;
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

@end
