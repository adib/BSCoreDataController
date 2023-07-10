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
    if(tableView == self.tableView) {
        const NSInteger section = [indexPath section];
        const NSInteger row = [indexPath row];
        
        BSUserPermissionSetupPresenter* const presenter = self.presenter;

        if(section == 0) {
            if(row == BSPermissionRowNotifications) {
                UITableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:BSUserPermissionSetupCellIdentifierNotifications];
                if(!cell) {
                    cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:BSUserPermissionSetupCellIdentifierNotifications];
                    // TODO: reload cell
                    cell.accessoryType = UITableViewCellAccessoryCheckmark;
                }
                if (@available(iOS 14.0, *)) {
                    UIListContentConfiguration* config = cell.defaultContentConfiguration;
                    config.text = presenter.notificationPermissionHeadingLabel;
                    config.secondaryText = presenter.notificationPermissionDetailLabel;
                    cell.contentConfiguration = config;
                } else {
                    cell.textLabel.text = presenter.notificationPermissionHeadingLabel;
                    cell.detailTextLabel.text = presenter.notificationPermissionDetailLabel;
                }
                return cell;
            } else if(row == BSPermissionRowContacts) {
                UITableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:BSUserPermissionSetupCellIdentifierContacts];
                if(!cell) {
                    cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:BSUserPermissionSetupCellIdentifierNotifications];
                    // TODO: reload cell
                    cell.accessoryType = UITableViewCellAccessoryCheckmark;
                }
                if (@available(iOS 14.0, *)) {
                    UIListContentConfiguration* config = cell.defaultContentConfiguration;
                    config.text = presenter.contactPermissionHeadingLabel;
                    config.secondaryText = presenter.contactPermissionDetailLabel;
                    cell.contentConfiguration = config;
                } else {
                    cell.textLabel.text = presenter.contactPermissionHeadingLabel;
                    cell.detailTextLabel.text = presenter.contactPermissionDetailLabel;
                }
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
        // TODO: Perform action
        [tableView deselectRowAtIndexPath:indexPath animated:YES];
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

- (void)didUpdateContactPermissionStatus {
   //  <#code#>
}


- (void)didUpdateNotificationPermissionStatus {
   //  <#code#>
}



@end
