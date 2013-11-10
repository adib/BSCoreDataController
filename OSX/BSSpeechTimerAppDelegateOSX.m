//
//  BSAppDelegate.m
//  SpeechTimer
//
//  Created by Sasmito Adibowo on 20-06-13.
//
//
#import "FoundationAdditions.h"
#import "AppKitAdditions.h"
#import "BSSpeechTimerDataController.h"

#import "BSSpeechTimerAppDelegateOSX.h"
#import "BSSpeechTimerDocument.h"
#import "BSSpeechTimerDisplayWindowController.h"
#import "BSSpeechTimerControlWindowController.h"
#import "BSSpeechHistoryListWindowControllerOSX.h"
#import "BSSpeechConfigWindowControllerOSX.h"
#import "BSSpeechTimerSettingsWindowControllerOSX.h"

@interface BSSpeechTimerAppDelegateOSX()


/*
@property (nonatomic,strong,readonly) BSSpeechTimerDisplayWindowController* speechTimerDisplayWindowController;
@property (nonatomic,strong,readonly) BSSpeechTimerControlWindowController* speechTimerControlWindowController;
@property (nonatomic,strong,readonly) BSSpeechHistoryListWindowControllerOSX* speechHistoryListWindowController;
@property (nonatomic,strong,readonly) BSSpeechConfigWindowControllerOSX* speechConfigViewController;
 */
@property (nonatomic,strong,readonly) BSSpeechTimerSettingsWindowControllerOSX* speechTimerSettingsWindowController;

@property (nonatomic,strong,readonly) NSString* applicationSupportFolderName;

@property (nonatomic,weak) BSSpeechTimerDocument* document;

@property (nonatomic,copy) NSDictionary* launchInfo;

@end



@implementation BSSpeechTimerAppDelegateOSX

// hockeyApp wants this
- (void)showMainApplicationWindow
{
    
    /*
    [self openDocumentsWithCompletionHandler:^(NSArray *openDocuments) {
        BSSpeechTimerDocument* document = [openDocuments firstObject];
        self.document = document;
    }];
     */
    [[BSSpeechTimerDataController defaultInstance] openWithCompletionHandler:^(BOOL success) {
        BSDebugLog(@"Open success: %@",@(success));
    }];
}

-(void) openDocumentsWithCompletionHandler:(void (^)(NSArray* openDocuments)) completionHandler
{
    NSFileManager* fileManager = [NSFileManager defaultManager];

    NSString* dataFileFolder = self.applicationSupportFolderName;
    NSString* documentFileName = [dataFileFolder stringByAppendingPathComponent:[BSSpeechTimerDocument defaultFileName]];
    BOOL itemExists = [fileManager fileExistsAtPath:documentFileName];
    NSURL* documentFileURL = [NSURL fileURLWithPath:documentFileName];
    NSDocumentController* docCtrl = [NSDocumentController sharedDocumentController];
    if (itemExists) {
        [docCtrl openDocumentWithContentsOfURL:documentFileURL display:NO completionHandler:^(NSDocument *document, BOOL documentWasAlreadyOpen, NSError *error) {
            if (error) {
                BSErrorLog(@"Error opening document: %@",error);
                if (completionHandler) {
                    completionHandler(nil);
                }
            } else {
                if (completionHandler) {
                    completionHandler(@[document]);
                }
            }
        }];
    } else {
        BSSpeechTimerDocument* document = [BSSpeechTimerDocument new];
        //BSSpeechTimerDocument* doc  = [BSSpeechTimerDocument alloc] initWithContentsOfURL:documentFileURL ofType:[BSSpeechTimerDocument defaultFileName] error:<#(NSError *__autoreleasing *)#>
        //[document setFileURL:documentFileURL];
        //[document setFileType:[document fileType]]
        //[document setFileType:@"speechTimer"];
        //[document setDraft:YES];
        //[document prepopulate];
        //[docCtrl addDocument:document];

        // let's try not to save it?
        
        [docCtrl addDocument:document];
        [document saveToURL:documentFileURL ofType:[document fileType] forSaveOperation:NSSaveOperation completionHandler:^(NSError *errorOrNil) {
            BSErrorLog(@"Error saving document: %@",errorOrNil);
            if (completionHandler) {
                completionHandler(@[document]);
            }
        }];
        
        
        /*
        if (completionHandler) {
            completionHandler(@[document]);
        }*/
    }
}

#pragma mark NSObject

+(void)initialize
{
    if (self == [BSSpeechTimerAppDelegateOSX class]) {
        
    }
}

#pragma mark NSApplicationDelegate


-(void)applicationWillFinishLaunching:(NSNotification *)notification
{
}

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification
{
    // Insert code here to initialize your application
    // [self.speechTimerDisplayWindowController showWindow:nil];
    //[self.speechTimerControlWindowController showWindow:nil];
    /*
    [self.speechHistoryListWindowController showWindow:nil];
    [self.speechConfigViewController showWindow:nil];
     */
    self.launchInfo = aNotification.userInfo;
    [self showMainApplicationWindow];
}

#pragma mark NSResponder

#pragma mark Property Access
/*
@synthesize speechTimerDisplayWindowController = _speechTimerDisplayWindowController;

-(BSSpeechTimerDisplayWindowController *)speechTimerDisplayWindowController
{
    if (!_speechTimerDisplayWindowController) {
        _speechTimerDisplayWindowController = [BSSpeechTimerDisplayWindowController new];
    }
    return _speechTimerDisplayWindowController;
}


@synthesize speechTimerControlWindowController = _speechTimerControlWindowController;

-(BSSpeechTimerControlWindowController *)speechTimerControlWindowController
{
    if (!_speechTimerControlWindowController) {
        _speechTimerControlWindowController = [BSSpeechTimerControlWindowController new];
    }
    return _speechTimerControlWindowController;
}

@synthesize speechHistoryListWindowController = _speechHistoryListWindowController;

-(BSSpeechHistoryListWindowControllerOSX *)speechHistoryListWindowController
{
    if (!_speechHistoryListWindowController) {
        _speechHistoryListWindowController = [BSSpeechHistoryListWindowControllerOSX new];
    }
    return _speechHistoryListWindowController;
}

@synthesize speechConfigViewController = _speechConfigViewController;

-(BSSpeechConfigWindowControllerOSX *)speechConfigViewController
{
    if (!_speechConfigViewController) {
        _speechConfigViewController = [BSSpeechConfigWindowControllerOSX new];
    }
    return _speechConfigViewController;
}
 */

@synthesize speechTimerSettingsWindowController = _speechTimerSettingsWindowController;

-(BSSpeechTimerSettingsWindowControllerOSX *)speechTimerSettingsWindowController
{
    if (!_speechTimerSettingsWindowController) {
        _speechTimerSettingsWindowController = [BSSpeechTimerSettingsWindowControllerOSX new];
    }
    return _speechTimerSettingsWindowController;
}

@synthesize applicationSupportFolderName = _applicationSupportFolderName;

-(NSString*) applicationSupportFolderName {
	if (!_applicationSupportFolderName) {
        NSError* setupError = nil;
        _applicationSupportFolderName = BSSetupApplicationSupportFolder(&setupError);
        if (setupError) {
            BSErrorLog(@"Error creating application support folder: %@",setupError);
        }
	}
	return _applicationSupportFolderName;
}


#pragma mark Action Handlers


- (IBAction)showPreferencesWindow:(id)sender
{
    [self.speechTimerSettingsWindowController showWindow:sender];
}

-(IBAction)showTimerControlsWindow:(id)sender
{
    [self.document showTimerControlsWindow:sender];
}

-(IBAction)showTimerDisplayWindow:(id)sender
{
    [self.document showTimerDisplayWindow:sender];
}

-(IBAction)showSpeechHistoryWindow:(id)sender
{
    [self.document showSpeechHistoryWindow:sender];
}

-(IBAction)showSpeechTypesWindow:(id)sender
{
    //[self.document showSpeechTypesWindow:sender];
    [[BSSpeechTimerDataController defaultInstance] showSpeechTypesWindow:sender];
}

@end
