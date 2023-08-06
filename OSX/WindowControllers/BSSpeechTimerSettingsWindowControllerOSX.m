//
//  BSSpeechTimerSettingsWindowControllerOSX.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//
#import <StoreKit/StoreKit.h>

#import "BSSpeechTimerSettingsWindowControllerOSX.h"
#import "BSPangaturKeluwihan.h"
#import "SpeechTimerConstants.h"
#import "BSUserInterfaceDefaults.h"


@interface BSSpeechTimerSettingsWindowControllerOSX ()<BSFMUserInteractionContextProvider>
@property (weak) IBOutlet NSButton *purchaseCustomSpeechTypesButton;
@property (weak) IBOutlet NSButton *restorePurchasesButton;

@end

@implementation BSSpeechTimerSettingsWindowControllerOSX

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
    BSUserInterfaceDefaults* defaults = [BSUserInterfaceDefaults defaultInstance];
    const NSSize windowGap = [defaults[@"windowGapSize"] sizeValue];
    
    // set the window to be in top-left, near the preferences menu.
    NSRect screenFrame = [[NSScreen mainScreen] visibleFrame];
    NSWindow* window = self.window;
    NSRect windowFrame = window.frame;
    windowFrame.origin.x = screenFrame.origin.x + windowGap.width;
    windowFrame.origin.y = screenFrame.origin.y + screenFrame.size.height - windowGap.height - windowFrame.size.height;
    [window setFrame:windowFrame display:NO];
    
#ifdef BETA_VERSION
    [self enableCustomSpeechTypesButton:YES];
    [self.purchaseCustomSpeechTypesButton setEnabled:NO];
    [self.restorePurchasesButton setEnabled:NO];
#else
    BSFMValidateFeature(BSSpeechTimerInAppCustomSpeechTypesProductID,BSFMPurchaseInteractionOptionNone, self, ^(BOOL featureValid) {
        [self enableCustomSpeechTypesButton:!featureValid];
    });
#endif //BETA_VERSION
}

-(void) enableCustomSpeechTypesButton:(BOOL) enabled
{
    NSButton* purchaseButton = self.purchaseCustomSpeechTypesButton;
    [purchaseButton setEnabled:enabled];
    if (enabled) {
        purchaseButton.title = NSLocalizedString(@"Purchase…",@"In App Purchase Button Title");
    } else {
        purchaseButton.title = NSLocalizedString(@"Purchased",@"In App Purchase Button Title");
    }
}

#pragma mark NSObject

+(id)new
{
    BSSpeechTimerSettingsWindowControllerOSX* ctrl = [[self alloc] initWithWindowNibName:@"BSSpeechTimerSettingsWindowControllerOSX"];
    return ctrl;
}

#pragma mark Command Handlers

- (IBAction)purchaseCustomSpeechTypes:(id)sender
{
#ifndef BETA_VERSION
    BSFMValidateFeature(BSSpeechTimerInAppCustomSpeechTypesProductID,BSFMPurchaseInteractionOptionPurchaseImmediate, self, ^(BOOL featureValid) {
        [self enableCustomSpeechTypesButton:!featureValid];
    });
#endif
}


- (IBAction)restorePurchases:(id)sender
{
    [[SKPaymentQueue defaultQueue] restoreCompletedTransactions];
}

@end
