//
//  BSSpeechConfigWindowControllerOSX.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//
#import "FoundationAdditions.h"
#import "AppKitAdditions.h"

#import "BSSpeechType.h"

#import "BSSpeechConfigWindowControllerOSX.h"

@interface BSSpeechConfigWindowControllerOSX ()
@property (strong) IBOutlet NSArrayController *speechTypeListArrayController;

@end

@implementation BSSpeechConfigWindowControllerOSX

+(id)new
{
    BSSpeechConfigWindowControllerOSX* ctrl = [[self alloc] initWithWindowNibName:@"BSSpeechConfigWindowControllerOSX"];
    return ctrl;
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
}

/*
-(void)setDocument:(NSDocument *)document
{
    [super setDocument:document];
    NSArrayController* speechTypesCtrl = self.speechTypeListArrayController;
    NSManagedObjectContext* objectContext = [self managedObjectContext];
    speechTypesCtrl.sortDescriptors = [BSSpeechType defaultSortDescriptors];
    speechTypesCtrl.managedObjectContext = objectContext;
    speechTypesCtrl.automaticallyPreparesContent = objectContext != nil;
}
 */

@end
