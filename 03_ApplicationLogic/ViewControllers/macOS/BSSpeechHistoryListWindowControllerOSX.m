//
//  BSSpeechHistoryListWindowControllerOSX.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//
#import "FoundationAdditions.h"
#import "CoreDataAdditions.h"
#import "BSSpeechTimerDataController.h"
#import "SpeechTimerConstants.h"
#import "BSSpeechTimerDataController.h"
#import "BSSpeechHistoryLogic.h"
#import "BSSpeechHistoryReport.h"
#import "BSSpeechLog.h"
#import "BSSpeechHistoryListWindowControllerOSX.h"
#import "BSSpeechTimerWindowControllerOSX_Private.h"

#import "SpeechReportFactory.h"

@interface BSSpeechHistoryListWindowControllerOSX () <NSSharingServiceDelegate,NSWindowDelegate,NSUserInterfaceValidations>

@property (strong) IBOutlet NSArrayController *speechHistoryListArrayController;

@end

@implementation BSSpeechHistoryListWindowControllerOSX


-(void) reload:(id) sender
{
    [self.speechHistoryListArrayController fetch:sender];
}

#pragma mark Property Access


-(NSManagedObjectContext*) managedObjectContext
{
    return self.speechHistoryLogic.managedObjectContext;
}


+(NSSet *)keyPathsForValuesAffectingManagedObjectContext
{
    static NSSet* set;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSSet setWithObjects:@"speechHistoryLogic", nil];
    });
    return set;
}


#pragma mark Notification Handlers

-(void) coreDataControllerStoresDidChange:(NSNotification*) notification
{
    if ([notification.object managedObjectContext] != self.managedObjectContext) {
        return;
    }
    [self reload:self];
}


-(void) dataAvailable:(NSNotification*) notification
{
    BSSpeechTimerDataController* ctrl = notification.object;
    //self.speechHistoryLogic = ctrl.speechHistoryLogic;
    [self reload:self];
}

#pragma mark NSObject

+(id)new
{
    BSSpeechHistoryListWindowControllerOSX* ctrl = [[self alloc] initWithWindowNibName:@"BSSpeechHistoryListWindowControllerOSX"];
    return ctrl;
}


-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

-(void)awakeFromNib
{
    [super awakeFromNib];
    self.speechHistoryListArrayController.sortDescriptors = [BSSpeechLog defaultSortDescriptors];
}

#pragma mark NSWindowController

- (id)initWithWindow:(NSWindow *)window
{
    self = [super initWithWindow:window];
    if (self) {
        // Initialization code here.
    }
    return self;
}

- (void)windowDidLoad
{
    [super windowDidLoad];
    
    // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(coreDataControllerStoresDidChange:) name:BSCoreDataControllerStoresDidChangeNotification object:nil];
    [nc addObserver:self selector:@selector(dataAvailable:) name:BSSpeechTimerDataAvailableNotification object:nil];
    // NSArrayController will take care of context merges.
}

#pragma mark NSSharingServiceDelegate

// TODO

#pragma mark NSUserInterfaceValidations

-(BOOL)validateUserInterfaceItem:(id<NSValidatedUserInterfaceItem>)anItem
{
    SEL action = [anItem action];
    if(action == @selector(exportSpeechHistory:)) {
        NSManagedObjectContext* objectContext = self.speechHistoryLogic.managedObjectContext;
        if (!objectContext) {
            return NO;
        }
        return [BSSpeechLog hasCompletedItemsInManagedObjectContext:objectContext];
    }
    return YES;
}

#pragma mark Command Handlers


- (IBAction)exportSpeechHistory:(id)sender
{
    BOOL toggledEnabled = NO;
    if ([sender respondsToSelector:@selector(setEnabled:)]) {
        [sender setEnabled:NO];
        toggledEnabled = YES;
    }
    void(^cleanup)(void) = ^{
        if (toggledEnabled) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [sender setEnabled:YES];
            });
        }
    };
    

    NSSavePanel* savePanel = [NSSavePanel savePanel];
    savePanel.allowedFileTypes = @[@"csv"];
    savePanel.nameFieldLabel = NSLocalizedString(@"Export CSV", @"Export CSV panel");
    savePanel.message = NSLocalizedString(@"Save the speech history as a CSV file", @"Export CSV panel");
    savePanel.nameFieldStringValue = @"speech-history.csv";
    [savePanel beginSheetModalForWindow:self.window completionHandler:^(NSInteger result) {
        if (result == NSFileHandlingPanelOKButton) {
            [[BSWebTracker defaultInstance] trackName:BSAnalyticsBeaconExport content:@"" term:@"export-csv"];
            NSURL* saveURL = savePanel.URL;
            
            NSDictionary* reportFactories = @{
                @"csv": [BSSpeechReportFactoryCSV new],
            };
            [self.speechHistoryLogic generateReportWithFactories:reportFactories completionHandler:^(NSDictionary<id,BSSpeechHistoryReport *> *reports, NSError *errorOrNil) {
                if (errorOrNil) {
                    DDLogWarn(@"Error generating report: %@",errorOrNil);
                    NSAlert* alert = [NSAlert alertWithError:errorOrNil];
                    [alert beginSheetModalForWindow:self.window completionHandler:^(NSModalResponse returnCode) {
                        cleanup();
                    }];
                } else {
                    [[NSOperationQueue defaultInstance] addOperationWithBlock:^{
                        NSData* csv = [reports[@"csv"].reportText dataUsingEncoding:NSUTF8StringEncoding];
                        [csv writeToURL:saveURL atomically:YES];
                        cleanup();
                    }];
                }
            }];
        } else {
            cleanup();
        }
    }];
}


-(IBAction)removeAllHistoryItems:(id)sender
{
    BSSpeechHistoryLogic* logic = self.speechHistoryLogic;
    NSAlert* alert = [NSAlert new];
    alert.alertStyle = NSAlertStyleWarning;
    alert.messageText = NSLocalizedString(@"Remove all completed speech records?", @"Remove records alert");
    alert.informativeText = NSLocalizedString(@"You cannot undo this removal",@"Remove records alert");
    [alert addButtonWithTitle:NSLocalizedString(@"Keep records", @"Remove records alert")];
    [alert addButtonWithTitle:NSLocalizedString(@"Delete records", @"Remove records alert")];
    
    [alert beginSheetModalForWindow:self.window completionHandler:^(NSModalResponse returnCode) {
        if (returnCode == NSAlertSecondButtonReturn) {
            [logic deleteAllHistoryItems];
        }
    }];
}
@end
