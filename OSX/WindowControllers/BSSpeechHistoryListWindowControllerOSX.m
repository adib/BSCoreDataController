//
//  BSSpeechHistoryListWindowControllerOSX.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//
#import <WebKit/WebKit.h>
#import "FoundationAdditions.h"
#import "CoreDataAdditions.h"
#import "BSSpeechTimerDataController.h"
#import "BSSpeechHistoryLogic.h"
#import "BSSpeechHistoryReport.h"
#import "BSSpeechLog.h"
#import "BSSpeechHistoryListWindowControllerOSX.h"
#import "BSSpeechTimerWindowControllerOSX_Private.h"

@interface BSSpeechHistoryListWindowControllerOSX () <NSSharingServiceDelegate>

@property (strong) IBOutlet NSArrayController *speechHistoryListArrayController;

@end

@implementation BSSpeechHistoryListWindowControllerOSX


+(WebPreferences*) defaultWebPreferences {
    static WebPreferences* obj;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        obj = [[WebPreferences alloc] initWithIdentifier:@"com.basilsalad.BSSpeechHistoryExport"];
        obj.defaultFontSize = 13;
        obj.standardFontFamily = @"HelveticaNeue";        
    });
    return obj;
}


+(NSDictionary*) defaultOptions
{
    static NSDictionary* options;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        options = @{
                    NSCharacterEncodingDocumentOption : @(NSUTF8StringEncoding),
                    NSWebPreferencesDocumentOption : [self defaultWebPreferences]
                    };
    });
    return options;
}

-(void) reload:(id) sender
{
    [self.speechHistoryListArrayController fetch:sender];
}


-(NSManagedObjectContext*) managedObjectContext
{
    return self.speechHistoryLogic.managedObjectContext;
}


#pragma mark Notification Handlers

-(void) coreDataControllerStoresDidChange:(NSNotification*) notification
{
    if ([notification.object managedObjectContext] != self.managedObjectContext) {
        return;
    }
    [self reload:self];
}



-(void) coreDataControllerDidMergeFromUbiquituousContentChanges:(NSNotification*) notification
{
    NSManagedObjectContext* objectContext = self.managedObjectContext;
    if ([notification.object managedObjectContext] != objectContext) {
        return;
    }
    NSDictionary* userInfo = notification.userInfo;
    NSArray* insertedObjects = [objectContext existingObjectsOfClass:[BSSpeechLog class] inCollection:userInfo[NSInsertedObjectsKey]];
    NSArray* deletedObjects = [objectContext existingObjectsOfClass:[BSSpeechLog class] inCollection:userInfo[NSDeletedObjectsKey]];
    
    NSArrayController* ctrl = self.speechHistoryListArrayController;
    if (deletedObjects) {
        [ctrl removeObjects:deletedObjects];
    }
    if (insertedObjects) {
        NSPredicate* filter = ctrl.filterPredicate;
        if (filter) {
            insertedObjects = [insertedObjects filteredArrayUsingPredicate:filter];
        }
        [ctrl addObjects:insertedObjects];
    }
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
    [nc addObserver:self selector:@selector(coreDataControllerDidMergeFromUbiquituousContentChanges:) name:BSCoreDataControllerDidMergeFromUbiquitousContentChanges object:nil];

}

#pragma mark NSSharingServiceDelegate

// TODO

#pragma mark Command Handlers

-(IBAction)mailSpeechHistory:(id)sender
{
    BOOL toggledEnabled = NO;
    if ([sender respondsToSelector:@selector(setEnabled:)]) {
        [sender setEnabled:NO];
        toggledEnabled = YES;
    }
    void(^cleanup)() = ^{
        if (toggledEnabled) {
            [sender setEnabled:YES];
        }
    };
    [self.speechHistoryLogic generateReportWithCompletionHandler:^(BSSpeechHistoryReport *report, NSError *errorOrNil) {
        if (errorOrNil) {
            BSErrorLog(@"Error generating report: %@",errorOrNil);
            NSAlert* alert = [NSAlert alertWithError:errorOrNil];
            [alert beginSheetModalForWindow:self.window completionHandler:^(NSModalResponse returnCode) {
                cleanup();
            }];
        } else {
            [[NSOperationQueue defaultInstance] addOperationWithBlock:^{
                NSUUID* uuid = [NSUUID new];
                NSString* tempDir = [NSTemporaryDirectory() stringByAppendingPathComponent:[uuid UUIDString]];
                NSFileManager* fm = [NSFileManager new];
                [fm createDirectoryAtPath:tempDir withIntermediateDirectories:YES attributes:nil error:nil];
                
                NSString* tempFile = [tempDir stringByAppendingPathComponent:@"report.csv"];
                NSURL* tempFileURL = [NSURL fileURLWithPath:tempFile];
                NSData* csv = [report reportCSV];
                [csv writeToURL:tempFileURL atomically:NO];
                
                NSDictionary* options = [[self class] defaultOptions];
                NSString* htmlText = [report reportHTML];
                NSData* textData = [NSData dataWithBytes:[htmlText UTF8String] length:[htmlText lengthOfBytesUsingEncoding:NSUTF8StringEncoding]];
                NSAttributedString* textAttributedString = [[NSAttributedString alloc] initWithHTML:textData options:options documentAttributes:nil];
                
                [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                    NSSharingService* mailShare = [NSSharingService sharingServiceNamed:NSSharingServiceNameComposeEmail];
                    NSArray* shareItems = @[textAttributedString,tempFileURL];
                    [mailShare performWithItems:shareItems];
                    cleanup();
                }];
            }];
        }
    }];
}


- (IBAction)exportSpeechHistory:(id)sender
{
    BOOL toggledEnabled = NO;
    if ([sender respondsToSelector:@selector(setEnabled:)]) {
        [sender setEnabled:NO];
        toggledEnabled = YES;
    }
    void(^cleanup)() = ^{
        if (toggledEnabled) {
            [sender setEnabled:YES];
        }
    };

    NSSavePanel* savePanel = [NSSavePanel savePanel];
    savePanel.allowedFileTypes = @[@"csv"];
    savePanel.nameFieldLabel = NSLocalizedString(@"Export CSV", @"Export CSV panel");
    savePanel.message = NSLocalizedString(@"Save the speech history as a CSV file", @"Export CSV panel");
    savePanel.nameFieldStringValue = @"speech-history.csv";
    [savePanel beginSheetModalForWindow:self.window completionHandler:^(NSInteger result) {
        if (result == NSFileHandlingPanelOKButton) {
            NSURL* saveURL = savePanel.URL;
            [self.speechHistoryLogic generateReportWithCompletionHandler:^(BSSpeechHistoryReport *report, NSError *errorOrNil) {
                if (errorOrNil) {
                    // TODO: display error
                    BSErrorLog(@"Error generating report: %@",errorOrNil);
                    NSAlert* alert = [NSAlert alertWithError:errorOrNil];
                    [alert beginSheetModalForWindow:self.window completionHandler:^(NSModalResponse returnCode) {
                        cleanup();
                    }];
                } else {
                    [[NSOperationQueue defaultInstance] addOperationWithBlock:^{
                        NSData* csv = [report reportCSV];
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
    NSAlert* alert = [NSAlert alertWithMessageText:NSLocalizedString(@"Remove all completed speech records?", @"Remove Records") defaultButton:NSLocalizedString(@"Keep records", @"Remove records") alternateButton:NSLocalizedString(@"Delete records",@"Remove records")  otherButton:nil informativeTextWithFormat:NSLocalizedString(@"You cannot undo this removal",@"Delete records")];
    [alert beginSheetModalForWindow:self.window completionHandler:^(NSModalResponse returnCode) {
        if (returnCode == NSAlertAlternateReturn) {
            [logic deleteAllHistoryItems];
        }
    }];
}
@end
