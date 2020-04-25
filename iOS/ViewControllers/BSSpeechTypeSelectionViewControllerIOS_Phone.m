//
//  BSSpeechTypeSelectionViewControllerIOS_Phone.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 14-10-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//

#import "BSUserInterfaceDefaults.h"
#import "BSSpeechTypeSelectionViewControllerIOS_Phone.h"
#import "BSSpeechTypeSelectionViewControllerIOS_Protected.h"

@interface BSSpeechTypeSelectionViewControllerIOS_Phone ()
    @property (nonatomic,weak) NSLayoutConstraint* speechTypePickerHeightConstraint;
@end

@implementation BSSpeechTypeSelectionViewControllerIOS_Phone {
    CGFloat _speechTypePickerOriginalHeight;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
    [nc addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];

}

-(void) configureLayoutConstraints {

    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    
    UIView* view = self.view;
    UITableView* oratorNameSelectionTableView = self.oratorNameSelectionTableView;
    UIPickerView* speechTypePicker = self.speechTypePicker;
    UITextField* oratorNameTextField = self.oratorNameTextField;
    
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
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[oratorNameSelectionTableView]-defaultVerticalGapMetric@defaultVerticalGapPriority-[oratorNameTextField(>=oratorNameTextFieldMinHeightMetric)]-separatorVerticalGapMetric@separatorVerticalGapPriority-[speechTypePicker]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    const NSOperatingSystemVersion iOS_11 = (NSOperatingSystemVersion){11, 0, 0};
    NSProcessInfo* processInfo = [NSProcessInfo processInfo];
    if (![processInfo isOperatingSystemAtLeastVersion:iOS_11]) {
        // Workaround for iOS 10 and earlier in iPhone
        // Add some spacing below the nav bar on phones.
        CGFloat navBarHeight = 64;
        self.edgesForExtendedLayout = UIRectEdgeTop;
        UIEdgeInsets contentInset = oratorNameSelectionTableView.contentInset;
        UIEdgeInsets scrollIndicatorInsets = oratorNameSelectionTableView.scrollIndicatorInsets;
        contentInset.top = navBarHeight;
        scrollIndicatorInsets.top = navBarHeight;
        oratorNameSelectionTableView.contentInset = contentInset;
        oratorNameSelectionTableView.scrollIndicatorInsets = scrollIndicatorInsets;
    } else {
        self.edgesForExtendedLayout = UIRectEdgeAll;
    }
}


- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}



-(void) keyboardWillShow:(NSNotification*) notification
{
    NSDictionary* userInfo = notification.userInfo;
    NSValue* keyboardFrameEnd = userInfo[UIKeyboardFrameEndUserInfoKey];
    NSNumber* keyboardAnimationDuration = userInfo[UIKeyboardAnimationDurationUserInfoKey];

    UIView* containerView = self.view;
    UIWindow* containerWindow = [containerView window];
    DDLogDebug(@"keyboard frame: %@",keyboardFrameEnd);
    CGRect keyboardFrame = [containerWindow convertRect:[keyboardFrameEnd CGRectValue] fromWindow:nil];
    keyboardFrame = [containerView convertRect:keyboardFrame fromView:nil];
    DDLogDebug(@"keyboard frame in local coordinate: %@",NSStringFromCGRect(keyboardFrame));
    
    CGFloat newPickerHeight = keyboardFrame.size.height;
    UIView* speechTypePicker = self.speechTypePicker;
    CGRect speechTypePickerFrame = [speechTypePicker frame];
    NSLayoutConstraint* speechTypePickerHeightConstraint = self.speechTypePickerHeightConstraint;
    
    _speechTypePickerOriginalHeight = speechTypePickerFrame.size.height;
    speechTypePickerHeightConstraint.constant = _speechTypePickerOriginalHeight;
    [containerView addConstraint:speechTypePickerHeightConstraint];
    
    [UIView animateWithDuration:[keyboardAnimationDuration doubleValue] animations:^{
        speechTypePickerHeightConstraint.constant = newPickerHeight;
        [containerView layoutIfNeeded];
    } completion:nil];
}


-(void) keyboardWillHide:(NSNotification*) notification
{
    NSDictionary* userInfo = notification.userInfo;
    NSNumber* keyboardAnimationDuration = userInfo[UIKeyboardAnimationDurationUserInfoKey];

    UIView* containerView = self.view;
    NSLayoutConstraint* speechTypePickerHeightConstraint = self.speechTypePickerHeightConstraint;
    [UIView animateWithDuration:[keyboardAnimationDuration doubleValue] animations:^{
        speechTypePickerHeightConstraint.constant = self->_speechTypePickerOriginalHeight;
        [containerView layoutIfNeeded];
    } completion:^(BOOL finished) {
        [containerView removeConstraint:speechTypePickerHeightConstraint];
    }];
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@synthesize speechTypePickerHeightConstraint = _speechTypePickerHeightConstraint;

-(NSLayoutConstraint *)speechTypePickerHeightConstraint
{
    // TODO: increase orator text field height
    // TODO: move location of speehc type selection on iPad to top
    NSLayoutConstraint* c = _speechTypePickerHeightConstraint;
    if (!c) {
        c = [NSLayoutConstraint constraintWithItem:self.speechTypePicker attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:0];
        _speechTypePickerHeightConstraint = c;
    }
    return c;
}


@end
