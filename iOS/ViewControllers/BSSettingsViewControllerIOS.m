//
//  BSSettingsViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//
#import <StoreKit/StoreKit.h>
#import "Flurry.h"

#import "BSSettingsViewControllerIOS.h"
#import "SpeechTimerConstants.h"
#import "BSPangaturKeluwihan.h"
#import "BSAdvertisingManager.h"
#import "FoundationAdditions.h"

#import "BSAudioLightController.h"

enum {
    BSSettingsViewControllerSectionAlert,
    BSSettingsViewControllerSectionPurchases,
    BSSettingsViewControllerSectionInfo,
    BSSettingsViewControllerSectionEnd
};

enum {
    BSSettingsViewControllerSectionTimeMarkSound,
    BSSettingsViewControllerSectionAlertLiftToFlag,
    BSSettingsViewControllerSectionTimeLight,
    BSSettingsViewControllerSectionAlertEnd
};

enum {
    BSSettingsViewControllerSectionPurchasesRestore,
    BSSettingsViewControllerSectionPurchasesUpgradePro,
    BSSettingsViewControllerSectionPurchasesEnd
};

enum {
    BSSettingsViewControllerSectionInfoTips,
    BSSettingsViewControllerSectionInfoMoreApplications,
    BSSettingsViewControllerSectionInfoAbout,
    BSSettingsViewControllerSectionInfoEnd
};


enum {
    BSSettingsViewControllerViewTagNone,
    BSSettingsViewControllerViewTagAlertTimeMarkSoundSwitch,
    BSSettingsViewControllerViewTagLiftToFlag,
    BSSettingsViewControllerViewTagTimeLight
};



@interface BSSettingsViewControllerIOS ()
    @property (nonatomic) BOOL proUpgradeDone;
@end


@implementation BSSettingsViewControllerIOS

-(id) init
{
    return [self initWithStyle:UITableViewStyleGrouped];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(featureValidation:) name:BSFMFeatureValidationNotification object:nil];

    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
 
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
#ifdef BETA_VERSION
    self.proUpgradeDone = YES;
#else
    BSSettingsViewControllerIOS __weak* weakSelf = self;
    BSFMValidateFeature(BSSpeechTimerInAppCustomSpeechTypesProductID,BSFMPurchaseInteractionOptionNone,^(BOOL enabled) {
        BSSettingsViewControllerIOS* strongSelf = weakSelf;
        if(!strongSelf) {
            return;
        }
        strongSelf.proUpgradeDone = enabled;
        if(strongSelf.tableView) {
            [strongSelf.tableView reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:BSSettingsViewControllerSectionPurchasesUpgradePro inSection:BSSettingsViewControllerSectionPurchases]] withRowAnimation:UITableViewRowAnimationAutomatic];
        }
    });
#endif
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return BSSettingsViewControllerSectionEnd;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    switch (section) {
        case BSSettingsViewControllerSectionAlert:
            return BSSettingsViewControllerSectionAlertEnd;
            break;
        case BSSettingsViewControllerSectionPurchases:
            return BSSettingsViewControllerSectionPurchasesEnd;
            break;
        case BSSettingsViewControllerSectionInfo:
            return BSSettingsViewControllerSectionInfoEnd;
            break;
            
    }
    return 0;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section
{
    switch (section) {
        case BSSettingsViewControllerSectionAlert:
            return NSLocalizedString(@"Alerts", @"Cell Header");
            break;
        case BSSettingsViewControllerSectionPurchases:
            return NSLocalizedString(@"Purchases",@"Cell Header");
            break;
        case BSSettingsViewControllerSectionInfo:
            return NSLocalizedString(@"Info",@"Cell Header");
            break;
    }
    return nil;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    const NSInteger section = [indexPath section];
    const NSInteger row = [indexPath row];
    NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];
    
    UITableViewCell* (^switchCell)(void) = ^{
        NSString* const cellID = @"switchCell";
        UITableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:cellID];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellID];
            //
            UISwitch* switchView = [[UISwitch alloc] initWithFrame:CGRectZero];
            [switchView addTarget:self
                           action:@selector(switchValueChanged:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = switchView;
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.detailTextLabel.lineBreakMode = NSLineBreakByWordWrapping;
            cell.detailTextLabel.adjustsFontSizeToFitWidth = YES;
            cell.detailTextLabel.numberOfLines = 0;
            cell.detailTextLabel.minimumScaleFactor = 0.6f;
        }
        return cell;
    };
    
    // Cell with subtitle text that takes action when tapped, no disclosure indicator
    UITableViewCell* (^detailActionCell)(void) = ^{
        NSString* const cellID = @"detailActionCell";
        UITableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:cellID];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellID];
            cell.textLabel.textColor = tableView.tintColor;
            cell.detailTextLabel.lineBreakMode = NSLineBreakByWordWrapping;
            cell.detailTextLabel.numberOfLines = 0;
            cell.detailTextLabel.minimumScaleFactor = 0.6f;
        }
        return cell;
    };
    
    // Cell with single-line text and disclosure indicator
    UITableViewCell* (^simpleActionCell)(void) = ^{
        NSString* const cellID = @"simpleActionCell";
        UITableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:cellID];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellID];
            cell.textLabel.textColor = tableView.tintColor;
        }
        return cell;
    };
    
    // Cell with subtitle and no disclosure indicator and does not respond to taps.
    UITableViewCell* (^detailInfoCell)(void) = ^{
        NSString* const cellID = @"detailInfoCell";
        UITableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:cellID];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellID];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.detailTextLabel.lineBreakMode = NSLineBreakByWordWrapping;
            cell.detailTextLabel.numberOfLines = 0;
            cell.detailTextLabel.minimumScaleFactor = 0.6f;
        }
        return cell;
    };

    UITableViewCell *cell;
    switch (section) {
        case BSSettingsViewControllerSectionAlert: {
            cell = switchCell();
            UISwitch* switchView = (UISwitch*) cell.accessoryView;
            
            switch (row) {
                case BSSettingsViewControllerSectionTimeMarkSound:
                    switchView.tag = BSSettingsViewControllerViewTagAlertTimeMarkSoundSwitch;
                    [switchView setOn:[userDefaults boolForKey:BSSpeechTimerPrefKeyTimeMarkAlert]];
                    cell.textLabel.text = NSLocalizedString(@"Beep on Change", @"Cell Text");
                    cell.detailTextLabel.text = NSLocalizedString(@"Plays sound (or vibrates) when the time mark changes.", @"Cell Text");
                    break;
                case BSSettingsViewControllerSectionAlertLiftToFlag:
                    switchView.tag = BSSettingsViewControllerViewTagLiftToFlag;
                    [switchView setOn:[userDefaults boolForKey:BSSpeechTimerPrefKeyAlertLiftToFlag]];
                    cell.textLabel.text = NSLocalizedString(@"Lift to Flag", @"Cell Text");
                    cell.detailTextLabel.text = NSLocalizedString(@"Automatically color the entire screen as according to the current time mark (green, yellow, or red) when the device is held upright.", @"Cell Text");
                    break;
                case BSSettingsViewControllerSectionTimeLight:
                    switchView.tag = BSSettingsViewControllerViewTagTimeLight;
                    [switchView setOn:[userDefaults boolForKey:BSAudioLightEnabledPrefKey]];
                    cell.textLabel.text = NSLocalizedString(@"Enable Time-A-Light", @"Cell Text");
                    cell.detailTextLabel.text = NSLocalizedString(@"Activates support for the Time-A-Light device connected to the headphone jack. See http://www.time-a-light.com for more information.", @"Cell Text");
                    break;
            }
        }   break;
        case BSSettingsViewControllerSectionPurchases: {
            cell = detailActionCell();
            switch (row) {
                case BSSettingsViewControllerSectionPurchasesRestore:
                    cell.textLabel.text = NSLocalizedString(@"Restore Purchases", @"Action");
                    cell.detailTextLabel.text = NSLocalizedString(@"Validates your current in-app purchases and re-activates features that you have purchased.", @"Action Detail");
                    break;
                case BSSettingsViewControllerSectionPurchasesUpgradePro:
                    cell.textLabel.text = NSLocalizedString(@"Upgrade: Custom Speech Types", @"Action");
                    cell.detailTextLabel.text = NSLocalizedString(@"Allows you to define your own speech types and customize their time mark values. This will also disable advertisements.", @"Action Detail");
                    cell.accessoryType = self.proUpgradeDone ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
                    break;
            }
            
        }   break;
        case BSSettingsViewControllerSectionInfo:
            switch (row) {
                case BSSettingsViewControllerSectionInfoTips:
                    cell = simpleActionCell();
                    cell.textLabel.text = NSLocalizedString(@"Tips",@"Action");
                    break;
                case BSSettingsViewControllerSectionInfoAbout: {
                    cell = detailInfoCell();

                    
                    NSDictionary* infoDictionary = [[NSBundle mainBundle] infoDictionary];
                    // TODO: choose a smaller image instead of the primary icon.
                    cell.imageView.image = [UIImage imageNamed:[infoDictionary[@"CFBundleIcons"][@"CFBundlePrimaryIcon"][@"CFBundleIconFiles"] firstObject]];
                    // setting corner radius here has no effect.
                    //cell.imageView.layer.cornerRadius = 2;
                    cell.textLabel.text = [BSGetAppDelegate() appDisplayName];
                    cell.detailTextLabel.text = [NSString stringWithFormat:NSLocalizedString(@"Version %@ (%@)", @"Version Info"),infoDictionary[@"CFBundleShortVersionString"],infoDictionary[@"CFBundleVersion"]];
                }   break;
                case BSSettingsViewControllerSectionInfoMoreApplications:
                    cell = simpleActionCell();
                    cell.textLabel.text = NSLocalizedString(@"More Applications",@"Action");
                    break;
            }
            break;
    }
    return cell;
}

/*
// Override to support conditional editing of the table view.
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Return NO if you do not want the specified item to be editable.
    return YES;
}
*/

/*
// Override to support editing the table view.
- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        // Delete the row from the data source
        [tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationFade];
    }   
    else if (editingStyle == UITableViewCellEditingStyleInsert) {
        // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
    }   
}
*/

/*
// Override to support rearranging the table view.
- (void)tableView:(UITableView *)tableView moveRowAtIndexPath:(NSIndexPath *)fromIndexPath toIndexPath:(NSIndexPath *)toIndexPath
{
}
*/

/*
// Override to support conditional rearranging of the table view.
- (BOOL)tableView:(UITableView *)tableView canMoveRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Return NO if you do not want the item to be re-orderable.
    return YES;
}
*/
#pragma mark Table View Delegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    const NSInteger section = [indexPath section];
    switch (section) {
        case BSSettingsViewControllerSectionAlert:
            return 90;
        case BSSettingsViewControllerSectionPurchases:
            return 68;
        default:
            break;
    }
    return 44;
}


- (NSIndexPath *)tableView:(UITableView *)tableView willSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    const NSInteger section = [indexPath section];
    switch (section) {
        case BSSettingsViewControllerSectionAlert:
            return nil;
            break;
    }
    return indexPath;
}


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    const NSInteger section = [indexPath section];
    const NSInteger row = [indexPath row];
    switch (section) {
        case BSSettingsViewControllerSectionPurchases:
        // todo: show purchases
            switch (row) {
                case BSSettingsViewControllerSectionPurchasesRestore:
#ifndef BETA_VERSION
                    [[SKPaymentQueue defaultQueue] restoreCompletedTransactions];
#endif
                    break;
                case BSSettingsViewControllerSectionPurchasesUpgradePro:
                    [Flurry logEvent:BSAnalyticsBeaconInAppPurchaseAttempt withParameters:@{BSAnalyticsParameterProductIDKey: BSSpeechTimerInAppCustomSpeechTypesProductID} timed:YES];
#ifndef BETA_VERSION
                    BSFMValidateFeature(BSSpeechTimerInAppCustomSpeechTypesProductID,BSFMPurchaseInteractionOptionPurchaseImmediate,^(BOOL featureValid) {
                        [Flurry endTimedEvent:BSAnalyticsBeaconInAppPurchaseAttempt withParameters:@{BSAnalyticsParameterProductIDKey: BSSpeechTimerInAppCustomSpeechTypesProductID, BSAnalyticsParameterFeatureValidated: @(featureValid)}];
                        self.proUpgradeDone = featureValid;
                        [tableView reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:BSSettingsViewControllerSectionPurchasesUpgradePro inSection:BSSettingsViewControllerSectionPurchases]] withRowAnimation:UITableViewRowAnimationAutomatic];
                        if (featureValid) {
                            [[BSAdvertisingManager defaultInstance] stopAdvertising];
                        }
                    });
#endif
                    break;
            }
            [tableView deselectRowAtIndexPath:indexPath animated:YES];
        break;
        case BSSettingsViewControllerSectionInfo:
            switch (row) {
                case BSSettingsViewControllerSectionInfoTips:
                    [Flurry logEvent:BSAnalyticsBeaconDisplayTips];
                    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:BSAppTipsURLString()]];
                    break;
                case BSSettingsViewControllerSectionInfoMoreApplications:
                    [Flurry logEvent:BSAnalyticsBeaconDisplayMobileStore];
                    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:BSMobileStoreURLString()]];
                    break;
            }
            [tableView deselectRowAtIndexPath:indexPath animated:YES];
        break;
    }
}

/*
#pragma mark - Navigation

// In a story board-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender
{
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
 */

#pragma mark Notification Handlers

-(void) featureValidation:(NSNotification*) notification {
    NSDictionary* userInfo = notification.userInfo;
    //BSSpeechTimerInAppCustomSpeechTypesProductID
    NSString* featureID = userInfo[BSFMFeatureIDKey];
    if([BSSpeechTimerInAppCustomSpeechTypesProductID isEqual:featureID]){
        NSNumber* featureEnabled = userInfo[BSFMFeatureEnabledKey];
        if(featureEnabled) {
            self.proUpgradeDone = [featureEnabled boolValue];
            [self.tableView reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:BSSettingsViewControllerSectionPurchasesUpgradePro inSection:BSSettingsViewControllerSectionPurchases]] withRowAnimation:UITableViewRowAnimationAutomatic];
        }
    }
}

#pragma mark Action Handlers

-(void) switchValueChanged:(id) sender
{
    if ([sender isKindOfClass:[UISwitch class]]) {
        NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];

        UISwitch* switchView = sender;
        switch (switchView.tag) {
            case BSSettingsViewControllerViewTagAlertTimeMarkSoundSwitch:
                [userDefaults setBool:switchView.on  forKey:BSSpeechTimerPrefKeyTimeMarkAlert];
                break;
            case BSSettingsViewControllerViewTagLiftToFlag:
                [userDefaults setBool:switchView.on  forKey:BSSpeechTimerPrefKeyAlertLiftToFlag];
                break;
            case BSSettingsViewControllerViewTagTimeLight:
                [userDefaults setBool:switchView.on forKey:BSAudioLightEnabledPrefKey];
                break;
        }
    }
}

@end
