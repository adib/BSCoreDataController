//
//  BSNotificationSetupViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 17/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <QuartzCore/QuartzCore.h>

#import "BSUserPermissionSetupViewControllerIOS.h"
#import "BSUserPermissionSetupPresenter.h"

@interface BSUserPermissionSetupViewControllerIOS ()<BSUserPermissionSetupPresenterOutput>

@property (weak, nonatomic) IBOutlet UILabel *notificationInfoLabel;

@property (weak, nonatomic) IBOutlet UIButton *notificationButton;

@end

typedef enum {
    BSPermissionRowNotifications,
    BSPermissionRowContacts,
    BSPermissionRowEnd
} BSPermissionRow;


NSString* const BSUserPermissionSetupCellIdentifierNotifications = @"BSUserPermissionSetupViewControllerIOS.Notifications";

NSString* const BSUserPermissionSetupCellIdentifierContacts = @"BSUserPermissionSetupViewControllerIOS.Contacts";

@implementation BSUserPermissionSetupViewControllerIOS

- (void)viewDidLoad {
    [super viewDidLoad];
    if (@available(iOS 10,*)) {
        self.notificationInfoLabel.adjustsFontForContentSizeCategory = YES;
    }
    // Do any additional setup after loading the view.
    [self.presenter configureOutput];
}

-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    CALayer* notificationButtonLayer = self.notificationButton.layer;
    notificationButtonLayer.cornerRadius = 4;
    notificationButtonLayer.borderColor = [self.navigationController.view.window.tintColor CGColor];
    notificationButtonLayer.borderWidth = 1;
    notificationButtonLayer.masksToBounds = YES;
    
    self.doneButton.enabled = self.presenter.canDismissDialog;
}


// MARK: - UITableViewController

// MARK: UITableViewDataSource

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(tableView == self.tableView) {
        if (section == 0) {
            return BSPermissionRowEnd;
        }
    }
    
    return 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    UITableViewCell* (^dequeueSubtitleCell)(NSString*) = ^UITableViewCell*(NSString* reuseIdentifier){
        UITableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:reuseIdentifier];
        if(!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:reuseIdentifier];
            // TODO: reload cell
            UILabel* accessoryLabel = [UILabel new];
            accessoryLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleCallout];
            accessoryLabel.text = @"🐶";
            [accessoryLabel sizeToFit];
            cell.accessoryType = UITableViewCellAccessoryNone;
            cell.accessoryView = accessoryLabel;
        }
        return cell;
    };
    
    void (^populateSubtitleCell)(UITableViewCell* cell, NSString* titleText, NSString* detailText, NSString* accessoryText)
    = ^void(UITableViewCell* cell, NSString* titleText, NSString* detailText, NSString* accessoryText) {
        if (@available(iOS 14.0, *)) {
            UIListContentConfiguration* config = cell.defaultContentConfiguration;
            config.text = titleText;
            config.secondaryText = detailText;
            cell.contentConfiguration = config;
        } else {
            cell.textLabel.text = titleText;
            cell.detailTextLabel.text = detailText;
        }
        UIView* accessoryView = cell.accessoryView;
        if([accessoryView isKindOfClass:[UILabel class]]) {
            UILabel* accessoryLabel = (UILabel*) accessoryView;
            accessoryLabel.text = accessoryText;
            [accessoryLabel sizeToFit];
        }
    };
    
    NSString* (^premisssionStatusSymbol)(BSUserPermissionStatus status) = ^NSString*(BSUserPermissionStatus status) {
        NSString* accessoryLabelValue;
        switch(status) {
            case BSUserPermissionStatusRequesting:
                accessoryLabelValue = @"⏳";
                break;
            case BSUserPermissionStatusGranted:
                accessoryLabelValue = @"✔️";
                break;
            case BSUserPermissionStatusRejected:
                accessoryLabelValue = @"❌";
                break;;
            default:
                accessoryLabelValue = @"⭕️";
                break;
                
        }
        return accessoryLabelValue;
    };
    
    if(tableView == self.tableView) {
        const NSInteger section = [indexPath section];
        const NSInteger row = [indexPath row];
        
        BSUserPermissionSetupPresenter* const presenter = self.presenter;

        if(section == 0) {
            if(row == BSPermissionRowNotifications) {
                UITableViewCell* cell = dequeueSubtitleCell(BSUserPermissionSetupCellIdentifierNotifications);
                
                populateSubtitleCell(
                    cell,
                    presenter.notificationPermissionHeadingLabel,
                    presenter.notificationPermissionDetailLabel,
                    premisssionStatusSymbol(presenter.notificationPermissionStatus)
                );
                return cell;
            } else if(row == BSPermissionRowContacts) {
                UITableViewCell* cell = dequeueSubtitleCell(BSUserPermissionSetupCellIdentifierContacts);
                populateSubtitleCell(
                    cell,
                    presenter.contactPermissionHeadingLabel,
                    presenter.contactPermissionDetailLabel,
                    premisssionStatusSymbol(presenter.contactPermissionStatus)
                );
                return cell;
            }
        }
    }
    return nil;
}



// MARK: UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(tableView == self.tableView) {
        const NSInteger section = [indexPath section];
        const NSInteger row = [indexPath row];
        if(section == 0) {
            [tableView deselectRowAtIndexPath:indexPath animated:YES];
            if(row == BSPermissionRowNotifications) {
                [self.presenter commandEnableNotification];
            } else if(row == BSPermissionRowContacts) {
                [self.presenter commandEnableContactAccess];
            }
        }
    }
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

// MARK: - Actions

- (IBAction)tapNotificationButton:(id)sender
{
    [self.presenter commandEnableNotification];
}

- (IBAction)dismiss:(id)sender
{
    [self.presenter commandOnboardingCompleted];
}


// MARK: - Properties

-(void)setPresenter:(BSUserPermissionSetupPresenter *)presenter
{
    if (_presenter != presenter) {
        _presenter = presenter;
        if (presenter) {
            presenter.output = self;
        }
    }
}

// MARK: - BSNotificationSetupPresenterOutput

-(void) setEnableNotificationButtonText:(NSString*) text enabled:(BOOL)enabled;
{
    [self.notificationButton setTitle:text forState:UIControlStateNormal];
    [self.notificationButton setTitle:text forState:UIControlStateHighlighted];
    [self.notificationButton setEnabled:enabled];
}

-(void) setNotificationInfoText:(NSString*) text;
{
    self.notificationInfoLabel.text = text;
}

-(void) dismiss;
{
    [self dismissViewControllerAnimated:YES completion:nil];
}


- (void)setNavigationTitle:(nonnull NSString *)title
{
    self.navigationItem.title = title;
}

- (void)didUpdateContactPermissionStatus
{

    [self.tableView reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:BSPermissionRowContacts inSection:0]] withRowAnimation:UITableViewRowAnimationAutomatic];
}


- (void)didUpdateNotificationPermissionStatus
{
    [self.tableView reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:BSPermissionRowNotifications inSection:0]] withRowAnimation:UITableViewRowAnimationAutomatic];
}

-(void)didUpdateCanDismissDialog
{
    self.doneButton.enabled = self.presenter.canDismissDialog;
}

@end
