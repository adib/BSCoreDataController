//
//  BSSettingsViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//

#import "BSSettingsViewControllerIOS.h"
#import "SpeechTimerConstants.h"
enum {
    BSSettingsViewControllerSectionAlert,
    BSSettingsViewControllerSectionPurchases,
    BSSettingsViewControllerSectionInfo,
    BSSettingsViewControllerSectionEnd
};

enum {
    BSSettingsViewControllerSectionAlertTimeMarkVibrate,
    BSSettingsViewControllerSectionAlertRedLightSound,
    BSSettingsViewControllerSectionAlertBlinkSound,
    BSSettingsViewControllerSectionAlertLiftToFlag,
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
    BSSettingsViewControllerViewTagAlertTimeMarkVibrateSwitch,
    BSSettingsViewControllerViewTagRedLightSound,
    BSSettingsViewControllerViewTagBlinkSound,
    BSSettingsViewControllerViewTagLiftToFlag
};



@interface BSSettingsViewControllerIOS ()

@end


@implementation BSSettingsViewControllerIOS

-(id) init
{
    return [self initWithStyle:UITableViewStyleGrouped];
}

- (void)viewDidLoad
{
    [super viewDidLoad];

    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
 
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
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
    
    UITableViewCell* (^switchCell)() = ^{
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
            cell.detailTextLabel.numberOfLines = 0;
            cell.detailTextLabel.minimumScaleFactor = 0.6f;
        }
        return cell;
    };
    
    // Cell with subtitle text that takes action when tapped, no disclosure indicator
    UITableViewCell* (^detailActionCell)() = ^{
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
    UITableViewCell* (^simpleActionCell)() = ^{
        NSString* const cellID = @"simpleActionCell";
        UITableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:cellID];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellID];
            cell.textLabel.textColor = tableView.tintColor;
        }
        return cell;
    };
    
    // Cell with subtitle and no disclosure indicator and does not respond to taps.
    UITableViewCell* (^detailInfoCell)() = ^{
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
                case BSSettingsViewControllerSectionAlertTimeMarkVibrate:
                    switchView.tag = BSSettingsViewControllerViewTagAlertTimeMarkVibrateSwitch;
                    [switchView setOn:[userDefaults boolForKey:BSSpeechTimerPrefKeyAlertTimeMarkVibrate]];
                    cell.textLabel.text = NSLocalizedString(@"Time Mark Sound/Vibrate", @"Cell Text");
                    cell.detailTextLabel.text = NSLocalizedString(@"Plays an alert sound (or vibrate) when the time mark changes into green or from green to yellow.", @"Cell Text");
                    break;
                case BSSettingsViewControllerSectionAlertRedLightSound:
                    switchView.tag = BSSettingsViewControllerViewTagRedLightSound;
                    [switchView setOn:[userDefaults boolForKey:BSSpeechTimerPrefKeyAlertRedLightSound]];
                    cell.textLabel.text = NSLocalizedString(@"Alert on Red", @"Cell Text");
                    cell.detailTextLabel.text = NSLocalizedString(@"Plays a louder alert sound (or vibrate) when the red time mark activates.", @"Cell Text");
                    break;
                case BSSettingsViewControllerSectionAlertBlinkSound:
                    switchView.tag = BSSettingsViewControllerViewTagAlertTimeMarkVibrateSwitch;
                    [switchView setOn:[userDefaults boolForKey:BSSpeechTimerPrefKeyAlertBlinkSound]];
                    cell.textLabel.text = NSLocalizedString(@"Alert on Blink", @"Cell Text");
                    cell.detailTextLabel.text = NSLocalizedString(@"Plays a warning sound (or vibrate) when the speech lasts longer than the allowed time.", @"Cell Text");
                    break;
                case BSSettingsViewControllerSectionAlertLiftToFlag:
                    switchView.tag = BSSettingsViewControllerViewTagLiftToFlag;
                    [switchView setOn:[userDefaults boolForKey:BSSpeechTimerPrefKeyAlertLiftToFlag]];
                    cell.textLabel.text = NSLocalizedString(@"Lift to Flag", @"Cell Text");
                    cell.detailTextLabel.text = NSLocalizedString(@"Colors the entire screen as according to the current time mark when the device is raised upright.", @"Cell Text");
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
                    cell.textLabel.text = NSLocalizedString(@"Upgrade to Pro", @"Action");
                    cell.detailTextLabel.text = NSLocalizedString(@"Allows you to define your own speech types and customize their time mark values.", @"Action Detail");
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
                    cell.textLabel.text = infoDictionary[BSAppDisplayName];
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
    void(^openWeb)() = ^(NSString* baseString) {
        NSDictionary* infoDictionary = [[NSBundle mainBundle] infoDictionary];
        NSString* appNameEscaped=[infoDictionary[BSAppDisplayName] stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
        NSString* appVersionEscaped = [infoDictionary[@"CFBundleShortVersionString"] stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
        NSString* url = [NSString stringWithFormat:@"%@?utm_campaign=Application&utm_source=%@&utm_medium=Application&utm_content=%@-%@&utm_term=MoreApplications",baseString,appNameEscaped,appNameEscaped,appVersionEscaped];
        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:url]];
    };
    const NSInteger section = [indexPath section];
    const NSInteger row = [indexPath row];
    switch (section) {
        case BSSettingsViewControllerSectionPurchases:
        // todo: show purchases
            switch (row) {
                case BSSettingsViewControllerSectionPurchasesRestore:
                    break;
                case BSSettingsViewControllerSectionPurchasesUpgradePro:
                    break;
            }
            [tableView deselectRowAtIndexPath:indexPath animated:YES];
        break;
        case BSSettingsViewControllerSectionInfo:
            switch (row) {
                case BSSettingsViewControllerSectionInfoTips:
                    openWeb(@"http://basilsalad.com/ios/speech-timer/tips/");
                    break;
                case BSSettingsViewControllerSectionInfoMoreApplications:
                    openWeb(@"http://basilsalad.com/mobile/");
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

#pragma mark Action Handlers

-(void) switchValueChanged:(id) sender
{
    if ([sender isKindOfClass:[UISwitch class]]) {
        NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];

        UISwitch* switchView = sender;
        switch (switchView.tag) {
            case BSSettingsViewControllerViewTagAlertTimeMarkVibrateSwitch:
                [userDefaults setBool:switchView.on  forKey:BSSpeechTimerPrefKeyAlertTimeMarkVibrate];
                break;
            case BSSettingsViewControllerViewTagRedLightSound:
                [userDefaults setBool:switchView.on  forKey:BSSpeechTimerPrefKeyAlertRedLightSound];
                break;
            case BSSettingsViewControllerViewTagBlinkSound:
                [userDefaults setBool:switchView.on  forKey:BSSpeechTimerPrefKeyAlertBlinkSound];
                break;
            case BSSettingsViewControllerViewTagLiftToFlag:
                [userDefaults setBool:switchView.on  forKey:BSSpeechTimerPrefKeyAlertLiftToFlag];
                break;
        }
    }
}

@end
