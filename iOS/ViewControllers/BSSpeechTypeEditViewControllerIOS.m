//
//  BSSpeechTypeEditViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 11-07-13.
//
//
#import "FoundationAdditions.h"
#import "SpeechTimerConstants.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechType.h"

#import "BSSpeechTypeEditViewControllerIOS.h"
#import "BSSpeechTypeEditViewController_Pad.h"
#import "BSSpeechTypeEditViewController_Phone.h"
#import "BSSpeechTimeMarkCellIOS.h"
#import "BSTextFieldCellIOS.h"
#import "BSTimerPickerCellIOS.h"
#import "BSTimerPickerViewIOS.h"

@interface BSSpeechTypeEditViewControllerIOS () <UITextFieldDelegate,BSTimerPickerViewIOSDelegate>

@property (nonatomic,strong) NSIndexPath* timerPickerCellIndexPath;

@property (nonatomic) BOOL dirty;
@end

enum BSSpeechTypeEditSection {
    BSSpeechTypeEditSectionSpeechTypeName,
    BSSpeechTypeEditSectionSpeechTimingNormal,
    BSSpeechTypeEditSectionSpeechTimingOvertime,
    BSSpeechTypeEditSectionEnd
};

enum BSSpeechTypeEditSpeechTimingNormal {
    BSSpeechTypeEditSpeechTimingNormalGreen,
    BSSpeechTypeEditSpeechTimingNormalYellow,
    BSSpeechTypeEditSpeechTimingNormalRed,
    BSSpeechTypeEditSpeechTimingNormalEnd
};

enum BSSpeechTypeEditSpeechTimingOvertime {
    BSSpeechTypeEditSpeechTimingOvertimeBlink,
    BSSpeechTypeEditSpeechTimingOvertimeStop,
    BSSpeechTypeEditSpeechTimingOvertimeEnd
};

enum BSSpeechTypeEditViewTag {
    BSSpeechTypeEditViewTagSpeechTypeTextField = 1
};

@implementation BSSpeechTypeEditViewControllerIOS {
    BSSpeechTimeMark _editingTimeMark;
}

+(NSString*) speechTypeNameCell
{
    return @"speechTypeNameCell";
}

+(NSString*) speechTimeMarkCell
{
    return @"speechTimeMarkCell";
}

+(NSString*) timerPickerCell
{
    return @"timerPickerCell";
}


-(NSIndexPath*) contentIndexPathForIndexPath:(NSIndexPath*) indexPath
{
    NSIndexPath* const timerPickerCellIndexPath = self.timerPickerCellIndexPath;
    if (timerPickerCellIndexPath && [timerPickerCellIndexPath section] == [indexPath section] && [timerPickerCellIndexPath row] <= [indexPath row]) {
        return [NSIndexPath indexPathForRow:indexPath.row-1 inSection:indexPath.section];
    } else {
        return indexPath;
    }
}


-(NSIndexPath*) indexPathForContentIndexPath:(NSIndexPath*) contentIndexPath
{
    NSIndexPath* const timerPickerCellIndexPath = self.timerPickerCellIndexPath;
    if (timerPickerCellIndexPath && [timerPickerCellIndexPath section] == [contentIndexPath section] && [timerPickerCellIndexPath row]  <= [contentIndexPath row]) {
        return [NSIndexPath indexPathForRow:contentIndexPath.row+1 inSection:contentIndexPath.section];
    } else {
        return contentIndexPath;
    }
}


-(void) timeMarkChanged:(NSNotification*) notification
{
    if(notification.object != self.speechType) {
        return;
    }
    
    NSArray* reloadIndexPaths =
    @[
      [self indexPathForContentIndexPath:[NSIndexPath indexPathForRow:BSSpeechTypeEditSpeechTimingNormalGreen inSection:BSSpeechTypeEditSectionSpeechTimingNormal]],
      [self indexPathForContentIndexPath:[NSIndexPath indexPathForRow:BSSpeechTypeEditSpeechTimingNormalYellow inSection:BSSpeechTypeEditSectionSpeechTimingNormal]],
    [self indexPathForContentIndexPath:[NSIndexPath indexPathForRow:BSSpeechTypeEditSpeechTimingNormalRed inSection:BSSpeechTypeEditSectionSpeechTimingNormal]],
                                  
    [self indexPathForContentIndexPath:[NSIndexPath indexPathForRow:BSSpeechTypeEditSpeechTimingOvertimeBlink inSection:BSSpeechTypeEditSectionSpeechTimingOvertime]],
    [self indexPathForContentIndexPath:[NSIndexPath indexPathForRow:BSSpeechTypeEditSpeechTimingOvertimeStop inSection:BSSpeechTypeEditSectionSpeechTimingOvertime]]
                                  ];
    BSDebugLog(@"reloadIndexPaths: %@",reloadIndexPaths);
    [self.tableView reloadRowsAtIndexPaths:reloadIndexPaths withRowAnimation:UITableViewRowAnimationNone];
}

-(void) contentSizeCategoryDidChange:(NSNotification*) notification
{
    [self.tableView reloadData];
}

#pragma mark NSObject

-(id)init
{
    return [self initWithStyle:UITableViewStyleGrouped];
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidLoad
{
    [super viewDidLoad];

    UITableView* tableView = self.tableView;
    [tableView registerClass:[BSSpeechTimeMarkCellIOS class] forCellReuseIdentifier:[[self class] speechTimeMarkCell]];
    [tableView registerClass:[BSTextFieldCellIOS class] forCellReuseIdentifier:[[self class] speechTypeNameCell]];
    [tableView registerClass:[BSTimerPickerCellIOS class] forCellReuseIdentifier:[[self class] timerPickerCell]];
    
    NSNotificationCenter* notificationCenter = [NSNotificationCenter defaultCenter];
    [notificationCenter addObserver:self selector:@selector(timeMarkChanged:) name:BSSpeechTimerModelTimeMarkChangedNotification object:nil];
    [notificationCenter addObserver:self selector:@selector(contentSizeCategoryDidChange:) name:UIContentSizeCategoryDidChangeNotification object:nil];
    self.dirty = NO;
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}


-(void) viewDidDisappear:(BOOL)animated
{
    [super viewDidDisappear:animated];
    if (self.dirty) {
        [[NSNotificationQueue defaultQueue] enqueueNotification:[NSNotification notificationWithName:BSSpeechTimerShouldSaveNotification object:self] postingStyle:NSPostWhenIdle];
    }
}

#pragma mark NSObject


+(instancetype)new
{
    BSSpeechTypeEditViewControllerIOS* ctrl;
    if ([UIDevice currentDevice].userInterfaceIdiom == UIUserInterfaceIdiomPad) {
        ctrl =  [[BSSpeechTypeEditViewController_Pad alloc] init];
    } else {
        ctrl = [[BSSpeechTypeEditViewController_Phone alloc] init];
    }
    ctrl.restorationClass = [ctrl class];
    ctrl.restorationIdentifier = NSStringFromClass([ctrl class]);
    return ctrl;
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    // Return the number of sections.
    return BSSpeechTypeEditSectionEnd;
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    NSInteger rows = 0;
    NSIndexPath* const timerPickerCellIndexPath = self.timerPickerCellIndexPath;
    switch (section) {
        case BSSpeechTypeEditSectionSpeechTypeName:
            rows = 1;
            break;
        case BSSpeechTypeEditSectionSpeechTimingNormal:
            rows = BSSpeechTypeEditSpeechTimingNormalEnd;
            if (timerPickerCellIndexPath  && [timerPickerCellIndexPath section] == section) {
                rows++;
            }
            break;
        case BSSpeechTypeEditSectionSpeechTimingOvertime:
            rows =  BSSpeechTypeEditSpeechTimingOvertimeEnd;
            if (timerPickerCellIndexPath && [timerPickerCellIndexPath section] == section) {
                rows++;
            }
            break;
    }
    return rows;
}


- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section
{
    switch (section) {
        case BSSpeechTypeEditSectionSpeechTypeName:
            return NSLocalizedString(@"Speech Type",@"Speech Type Edit");
        case BSSpeechTypeEditSectionSpeechTimingNormal:
            return NSLocalizedString(@"Timings",@"Speech Type Edit");
        case BSSpeechTypeEditSectionSpeechTimingOvertime:
            return NSLocalizedString(@"Hard Limits",@"Speech Type Edit");
    }
    return @"";
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    BSUserInterfaceDefaults* const params = [BSUserInterfaceDefaults defaultInstance];
    NSIndexPath* const timerPickerCellIndexPath = self.timerPickerCellIndexPath;

    if (timerPickerCellIndexPath && [timerPickerCellIndexPath section] == indexPath.section && [timerPickerCellIndexPath row] == [indexPath row]) {
        BSTimerPickerCellIOS* timerPickerCell = [tableView dequeueReusableCellWithIdentifier:[[self class] timerPickerCell] forIndexPath:indexPath];
        timerPickerCell.timerPickerView.delegate = self;
        NSIndexPath* contentIndexPath = [self contentIndexPathForIndexPath:indexPath];
        switch (contentIndexPath.section) {
            case BSSpeechTypeEditSectionSpeechTimingNormal:
                switch (contentIndexPath.row) {
                    case BSSpeechTypeEditSpeechTimingNormalGreen:
                        timerPickerCell.timerPickerView.selectedTime = self.speechType.timeMarkGreenValue;
                        break;
                    case BSSpeechTypeEditSpeechTimingNormalYellow:
                        timerPickerCell.timerPickerView.selectedTime = self.speechType.timeMarkYellowValue;;
                        break;
                    case BSSpeechTypeEditSpeechTimingNormalRed:
                        timerPickerCell.timerPickerView.selectedTime = self.speechType.timeMarkRedValue;
                        break;
                }
                break;
            case BSSpeechTypeEditSectionSpeechTimingOvertime:
                switch (contentIndexPath.row) {
                    case BSSpeechTypeEditSpeechTimingOvertimeBlink:
                        timerPickerCell.timerPickerView.selectedTime = self.speechType.timeMarkBlinkValue;
                        break;
                    case BSSpeechTypeEditSpeechTimingOvertimeStop:
                        timerPickerCell.timerPickerView.selectedTime = self.speechType.timeMarkStopValue;
                        break;
                }
                break;
        }
        timerPickerCell.selectionStyle = UITableViewCellSelectionStyleNone;
        return timerPickerCell;
    } else {
        NSIndexPath* contentIndexPath = [self contentIndexPathForIndexPath:indexPath];
        switch (contentIndexPath.section) {
            case BSSpeechTypeEditSectionSpeechTypeName: {
                BSTextFieldCellIOS* textCell = [tableView dequeueReusableCellWithIdentifier:[[self class] speechTypeNameCell] forIndexPath:indexPath];
                UITextField* textField = textCell.textField;
                textField.text = self.speechType.speechTypeName;
                textField.placeholder = NSLocalizedString(@"Speech type name", @"Speech Type Placeholder");
                textField.tag = BSSpeechTypeEditViewTagSpeechTypeTextField;
                textField.clearsOnBeginEditing = NO;
                textField.clearsOnInsertion = NO;
                textField.clearButtonMode = UITextFieldViewModeWhileEditing;
                textField.returnKeyType = UIReturnKeyDone;
                textField.enablesReturnKeyAutomatically = YES;
                textField.autocapitalizationType = UITextAutocapitalizationTypeWords;
                textField.delegate = self;
                textCell.selectionStyle = UITableViewCellSelectionStyleNone;
                return textCell;
            }   break;
            case BSSpeechTypeEditSectionSpeechTimingNormal: {
                    BSSpeechTimeMarkCellIOS* timeMarkCell = [tableView dequeueReusableCellWithIdentifier:[[self class] speechTimeMarkCell] forIndexPath:indexPath];
                    switch (contentIndexPath.row) {
                        case BSSpeechTypeEditSpeechTimingNormalGreen:
                            timeMarkCell.timerIndicatorGreenLabel.backgroundColor = params[@"timerIndicatorGreenBackgroundColor"];
                            timeMarkCell.timerIndicatorGreenLabel.text = NSLocalizedString(@"Green", @"Time Mark");
                            timeMarkCell.timerNumericDisplayLabel.text = self.speechType.timeMarkGreenLabel;
                            break;
                        case BSSpeechTypeEditSpeechTimingNormalYellow:
                            timeMarkCell.timerIndicatorYellowLabel.backgroundColor = params[@"timerIndicatorYellowBackgroundColor"];
                            timeMarkCell.timerIndicatorYellowLabel.text = NSLocalizedString(@"Yellow", @"Time Mark");
                            timeMarkCell.timerNumericDisplayLabel.text = self.speechType.timeMarkYellowLabel;
                            break;
                        case BSSpeechTypeEditSpeechTimingNormalRed:
                            timeMarkCell.timerIndicatorRedLabel.backgroundColor = params[@"timerIndicatorRedBackgroundColor"];
                            timeMarkCell.timerIndicatorRedLabel.text = NSLocalizedString(@"Red", @"Time Mark");
                            timeMarkCell.timerNumericDisplayLabel.text = self.speechType.timeMarkRedLabel;
                            break;
                    }
                    timeMarkCell.selectionStyle = UITableViewCellSelectionStyleNone;
                    return timeMarkCell;
                }   break;
            case BSSpeechTypeEditSectionSpeechTimingOvertime: {
                    BSSpeechTimeMarkCellIOS* timeMarkCell = [tableView dequeueReusableCellWithIdentifier:[[self class] speechTimeMarkCell] forIndexPath:indexPath];
                    switch (contentIndexPath.row) {
                        case BSSpeechTypeEditSpeechTimingOvertimeBlink:
                            timeMarkCell.timerIndicatorGreenLabel.backgroundColor = params[@"timerIndicatorGreenBackgroundColor"];
                            timeMarkCell.timerIndicatorGreenLabel.text = NSLocalizedString(@"Blink", @"Time Mark");
                            timeMarkCell.timerIndicatorYellowLabel.backgroundColor = params[@"timerIndicatorYellowBackgroundColor"];
                            timeMarkCell.timerIndicatorYellowLabel.text = NSLocalizedString(@"Blink", @"Time Mark");
                            timeMarkCell.timerIndicatorRedLabel.backgroundColor = params[@"timerIndicatorRedBackgroundColor"];
                            timeMarkCell.timerIndicatorRedLabel.text = NSLocalizedString(@"Blink", @"Time Mark");
                            timeMarkCell.timerNumericDisplayLabel.text = self.speechType.timeMarkBlinkLabel;
                            //timeMarkCell.tag = BSSpeechTimeMarkBlink;
                            break;
                        case BSSpeechTypeEditSpeechTimingOvertimeStop: {
                            timeMarkCell.timerIndicatorGreenLabel.text = NSLocalizedString(@"Stop", @"Time Mark");
                            timeMarkCell.timerIndicatorYellowLabel.text = NSLocalizedString(@"Stop", @"Time Mark");
                            timeMarkCell.timerIndicatorRedLabel.text = NSLocalizedString(@"Stop", @"Time Mark");
                            timeMarkCell.timerNumericDisplayLabel.text = self.speechType.timeMarkStopLabel;
                            //timeMarkCell.tag = BSSpeechTimeMarkStop;
                            break;
                        }
                    }
                    timeMarkCell.selectionStyle = UITableViewCellSelectionStyleNone;
                    return timeMarkCell;
                }
                break;
        }
    }
    return nil;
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

#pragma mark UITableViewDelegate

// TODO: fix this

- (NSIndexPath *)tableView:(UITableView *)tableView willSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    BSDebugLog(@"indexPath: %@",indexPath);
    NSIndexPath* selectIndexPath = indexPath;
    NSArray* reloadIndexPaths = nil;
    switch (indexPath.section) {
        case BSSpeechTypeEditSectionSpeechTimingNormal:
        case BSSpeechTypeEditSectionSpeechTimingOvertime: {
            NSIndexPath* timerPickerCellIndexPath = self.timerPickerCellIndexPath;
            [tableView beginUpdates];
            // timer picker already present - move it
            if (timerPickerCellIndexPath) {
                if (indexPath.section == timerPickerCellIndexPath.section && indexPath.row == timerPickerCellIndexPath.row - 1) {
                        // just close timer picker.
                        self.timerPickerCellIndexPath = nil;
                        [tableView deleteRowsAtIndexPaths:@[timerPickerCellIndexPath] withRowAnimation:UITableViewRowAnimationMiddle];
                } else {
                    // move it
                    int offset = indexPath.section != timerPickerCellIndexPath.section || timerPickerCellIndexPath.row > indexPath.row ? 1 : 0;
                    NSIndexPath* targetTimerPickerCellIndexPath = [NSIndexPath indexPathForRow:indexPath.row+offset inSection:indexPath.section];
                    self.timerPickerCellIndexPath = targetTimerPickerCellIndexPath;
                    [tableView moveRowAtIndexPath:timerPickerCellIndexPath toIndexPath:targetTimerPickerCellIndexPath];
                    reloadIndexPaths = @[targetTimerPickerCellIndexPath];
                    selectIndexPath = targetTimerPickerCellIndexPath;
                }
            } else {
                // not yet present - open it.
                timerPickerCellIndexPath = [NSIndexPath indexPathForRow:indexPath.row+1 inSection:indexPath.section];
                self.timerPickerCellIndexPath = timerPickerCellIndexPath;
                [tableView insertRowsAtIndexPaths:@[timerPickerCellIndexPath] withRowAnimation:UITableViewRowAnimationMiddle];
                selectIndexPath = timerPickerCellIndexPath;
            }
            [tableView endUpdates];
        } break;
    }
    if (reloadIndexPaths) {
        [tableView reloadRowsAtIndexPaths:reloadIndexPaths withRowAnimation:UITableViewRowAnimationAutomatic];
    }
    return selectIndexPath;
}


- (NSIndexPath *)tableView:(UITableView *)tableView willDeselectRowAtIndexPath:(NSIndexPath *)indexPath
{
    BSDebugLog(@"indexPath: %@",indexPath);
    return indexPath;
}


- (void)tableView:(UITableView *)tableView didDeselectRowAtIndexPath:(NSIndexPath *)indexPath
{
    BSDebugLog(@"indexPath: %@",indexPath);
}


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    BSDebugLog(@"indexPath: %@",indexPath);
    if (self.timerPickerCellIndexPath && [indexPath isEqual:self.timerPickerCellIndexPath]) {
        [tableView scrollToNearestSelectedRowAtScrollPosition:UITableViewScrollPositionNone animated:YES];
    }
}


- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if ([self.timerPickerCellIndexPath isEqual:indexPath]) {
        return 216;
    }
    NSIndexPath* contentIndexPath = [self contentIndexPathForIndexPath:indexPath];
    switch (contentIndexPath.section) {
        case BSSpeechTypeEditSectionSpeechTypeName:
            return [BSTextFieldCellIOS defaultHeight];
            break;
        default:
            return [BSSpeechTimeMarkCellIOS defaultHeight];
            break;
    }

    return 44;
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
#pragma mark UITextFieldDelegate

- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
    if (textField.tag == BSSpeechTypeEditViewTagSpeechTypeTextField) {
        [textField resignFirstResponder];
    }
    return YES;
}

- (void)textFieldDidEndEditing:(UITextField *)textField
{
    if (textField.tag == BSSpeechTypeEditViewTagSpeechTypeTextField) {
        BSDebugLog(@"End editing of speech type");
        self.speechType.speechTypeName = textField.text;
        self.dirty = YES;
    }
}

#pragma mark BSTimerPickerViewIOSDelegate


-(void) timerPickerViewSelectedTimeDidChange:(BSTimerPickerViewIOS*) timerPickerView;
{
    NSIndexPath* timerPickerCellIndexPath = self.timerPickerCellIndexPath;
    if (!timerPickerCellIndexPath) {
        return;
    }
    NSIndexPath* contentIndexPath = [self contentIndexPathForIndexPath:timerPickerCellIndexPath];
    switch (contentIndexPath.section) {
        case BSSpeechTypeEditSectionSpeechTimingNormal:
            switch (contentIndexPath.row) {
                case BSSpeechTypeEditSpeechTimingNormalGreen:
                    [self.speechType setTimeMark:BSSpeechTimeMarkGreen atTime:timerPickerView.selectedTime];
                    break;
                case BSSpeechTypeEditSpeechTimingNormalYellow:
                    [self.speechType setTimeMark:BSSpeechTimeMarkYellow atTime:timerPickerView.selectedTime];
                    break;
                case BSSpeechTypeEditSpeechTimingNormalRed:
                    [self.speechType setTimeMark:BSSpeechTimeMarkRed atTime:timerPickerView.selectedTime];
                    break;
            }
            break;
        case BSSpeechTypeEditSectionSpeechTimingOvertime:
            switch (contentIndexPath.row) {
                case BSSpeechTypeEditSpeechTimingOvertimeBlink:
                    [self.speechType setTimeMark:BSSpeechTimeMarkBlink atTime:timerPickerView.selectedTime];
                    break;
                case BSSpeechTypeEditSpeechTimingOvertimeStop:
                    [self.speechType setTimeMark:BSSpeechTimeMarkStop atTime:timerPickerView.selectedTime];
                    break;
            }
            break;
    }
    self.dirty = YES;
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
