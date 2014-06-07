//
//  BSSpeechHistoryListViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//
#import <MessageUI/MessageUI.h>
#import "Flurry.h"
#import "FoundationAdditions.h"
#import "BSSpeechHistoryListViewControllerIOS.h"
#import "BSSpeechHistoryLogic.h"
#import "BSSpeechHistoryCellViewIOS.h"
#import "SpeechTimerConstants.h"
#import "BSSpeechHistoryReport.h"
#import "BSSpeechTimerDataController.h"
#import "BSAdvertisingManager.h"

enum {
    BSSpeechHistoryListViewControllerViewTagNone,
    BSSpeechHistoryListViewControllerViewTagClearHistoryPrompt
};

@interface BSSpeechHistoryListViewControllerIOS ()<UIActionSheetDelegate,MFMailComposeViewControllerDelegate>
    @property (nonatomic,weak) UIBarButtonItem* clearButton;
    @property (nonatomic,weak) UIBarButtonItem* composeButton;

    @property (nonatomic) BOOL viewVisible;
    @property (nonatomic) BOOL needsReload;
@end

@implementation BSSpeechHistoryListViewControllerIOS

-(void) reloadIfVisible
{
    if (self.viewVisible) {
        [self.tableView reloadData];
        self.needsReload = NO;
    } else {
        self.needsReload = YES;
    }
}

#pragma mark Notification Handlers

-(void) reloadSpeechHistory:(NSNotification*) notification
{
    if (notification.object != self.speechHistoryLogic) {
        return;
    }
    [self reloadIfVisible];
}


-(void) documentAvailable:(NSNotification*) notification
{
    BSSpeechTimerDataController* ctrl = notification.object;
    self.speechHistoryLogic = ctrl.speechHistoryLogic;
    [self reloadIfVisible];
}

-(void) contentSizeCategoryDidChange:(NSNotification*) notification
{
    UITableView* tableView = self.tableView;
    tableView.rowHeight = [BSSpeechHistoryCellViewIOS defaultHeight];
    [self reloadIfVisible];
}


#pragma mark Property Access

#pragma mark UIViewController


- (void)viewDidLoad
{
    [super viewDidLoad];
    
    
    UINavigationItem* navigationItem = self.navigationItem;
    UIBarButtonItem* clearButton = [[UIBarButtonItem alloc]  initWithBarButtonSystemItem:UIBarButtonSystemItemTrash target:self action:@selector(onClearButtonTapped:)];
    UIBarButtonItem* composeButton = [[UIBarButtonItem alloc]  initWithBarButtonSystemItem:UIBarButtonSystemItemCompose target:self action:@selector(onExportButtonTapped:)];

    navigationItem.leftBarButtonItem = clearButton;
    navigationItem.rightBarButtonItem = composeButton;
    self.clearButton = clearButton;
    self.composeButton = composeButton;
 
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(documentAvailable:) name:BSSpeechTimerDataAvailableNotification object:nil];
    [nc addObserver:self selector:@selector(reloadSpeechHistory:) name:BSSpeechHistoryLogicReloadHistoryNotification object:nil];
    [nc addObserver:self selector:@selector(contentSizeCategoryDidChange:) name:UIContentSizeCategoryDidChangeNotification object:nil];
    self.needsReload = YES;
}


- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    if (!self.viewVisible) {
        [self.speechHistoryLogic clearData];
        self.needsReload = YES;
    }
}

-(void) viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    self.viewVisible = YES;
    if (self.needsReload) {
        [self.tableView reloadData];
        self.needsReload = NO;
    }
}


-(void) viewDidDisappear:(BOOL)animated
{
    [super viewDidDisappear:animated];
    self.viewVisible = NO;
}

#pragma mark NSObject

-(id) init
{
    return [self initWithStyle:UITableViewStyleGrouped];
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark UIViewController

-(void)encodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super encodeRestorableStateWithCoder:coder];
}

-(void)decodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super decodeRestorableStateWithCoder:coder];
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    NSInteger count =  self.speechHistoryLogic.countOfHistoryLabels;
    DDLogDebug(@"section count: %d",(int)count);
    return count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    NSInteger rows = [self.speechHistoryLogic countOfSpeechTimersAtHistoryIndex:section];
    DDLogDebug(@"section: %d rows: %d",(int) section,(int) rows);
    return rows;
}

-(NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section
{
    BSSpeechHistoryLogic* historyLogic = self.speechHistoryLogic;
 	NSUInteger count = [historyLogic countOfHistoryLabels];
	if (section < count) {
        return [historyLogic formattedHistoryLabelAtIndex:section];
    }
    return NSLocalizedString(@"(empty)",@"Empty list");
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* const historyCellID = @"speechHistoryCellID";
    BSSpeechHistoryCellViewIOS* cell = [tableView dequeueReusableCellWithIdentifier:historyCellID];
    if (!cell) {
        cell  = [[BSSpeechHistoryCellViewIOS alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:historyCellID];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }

    BSSpeechTimerModel* model = [self.speechHistoryLogic speechTimerAtHindex:indexPath.row atHistoryIndex:indexPath.section];
    [cell populateFromTimerModel:model];
    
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

#pragma mark - Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    BSSpeechTimerModel* model = [self.speechHistoryLogic speechTimerAtHindex:indexPath.row atHistoryIndex:indexPath.section];
    if (model) {
        return [BSSpeechHistoryCellViewIOS estimateHeightFromTimerModel:model];
    }
    return 44;
}


#pragma mark Action Handlers

-(void) onClearButtonTapped:(id) sender
{
    UIActionSheet* sheet = [[UIActionSheet alloc]
                             initWithTitle:NSLocalizedString(@"Clear speech history?",@"Speech History clear prompt")
                             delegate:self
                             cancelButtonTitle:NSLocalizedString(@"No, don't clear.",@"Speech History clear prompt")
                             destructiveButtonTitle:NSLocalizedString(@"Remove all records.",@"Speech History clear prompt")
                             otherButtonTitles:nil];
    sheet.tag = BSSpeechHistoryListViewControllerViewTagClearHistoryPrompt;
    [sheet showInView:self.view];
}


-(void) onExportButtonTapped:(id) sender
{
    if (![MFMailComposeViewController canSendMail]) {
        UIAlertView* alert = [[UIAlertView alloc] initWithTitle:NSLocalizedString(@"Cannot send e-mail",@"Speech history export") message:NSLocalizedString(@"You will need to configure e-mail in your device.",@"Speech history export") delegate:nil cancelButtonTitle:NSLocalizedString(@"OK",@"Speech history export") otherButtonTitles:nil];
        [alert show];
        return;
    }

    UIBarButtonItem* clearButton = self.clearButton;
    UIBarButtonItem* composeButton = self.composeButton;
    clearButton.enabled = NO;
    composeButton.enabled = NO;
    [self.speechHistoryLogic generateReportWithCompletionHandler:^(BSSpeechHistoryReport *report, NSError *errorOrNil) {
        clearButton.enabled = YES;
        composeButton.enabled = YES;
        
        MFMailComposeViewController* mailComposer = [MFMailComposeViewController new];
        mailComposer.mailComposeDelegate = self;
        [mailComposer setSubject:NSLocalizedString(@"Speech History",@"speech history e-mail subject")];
        [mailComposer setMessageBody:report.reportHTML  isHTML:YES];
        [mailComposer addAttachmentData:report.reportCSV mimeType:@"text/csv" fileName:@"speech_history.csv"];
        [mailComposer setToRecipients:report.mailRecipients];
        [self presentViewController:mailComposer animated:YES completion:nil];
    }];
    
#if TARGET_OS_IPHONE
    [Flurry logEvent:BSAnalyticsBeaconExport timed:NO];
#endif

}


#pragma mark UIActionSheetDelegate

- (void)actionSheet:(UIActionSheet *)actionSheet didDismissWithButtonIndex:(NSInteger)buttonIndex {
	switch (actionSheet.tag) {
		case BSSpeechHistoryListViewControllerViewTagClearHistoryPrompt:
			if (buttonIndex == 0) {
                UITableView* tableView = self.tableView;
                id<UITableViewDataSource> dataSource = tableView.dataSource;
                NSInteger sections = [dataSource numberOfSectionsInTableView:tableView];
                [self.speechHistoryLogic deleteAllHistoryItems];
                [tableView deleteSections:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, sections)] withRowAnimation:UITableViewRowAnimationAutomatic];
                
            }
            break;
    }
}

#pragma mark MFMailComposeViewControllerDelegate

- (void)mailComposeController:(MFMailComposeViewController*)controller didFinishWithResult:(MFMailComposeResult)result error:(NSError*)error
{
    [self dismissViewControllerAnimated:YES completion:nil];
}


@end
