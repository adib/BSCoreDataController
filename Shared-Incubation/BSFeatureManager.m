//
//  BSFeatureManager.m
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 24-05-13.
//  Copyright (c) 2013 Basil Salad Software. All rights reserved.
//

#import "FoundationAdditionsMacros.h"
#import "FoundationAdditions.h"
#import "TextUtilities.h"
#import "BSFeatureManager_Private.h"
#if TARGET_OS_IPHONE
#import "BSAlertViewDelegateBlock.h"
#endif


#import "BSFeatureManager.h"

// ---

NSString* const BSAppStoreReceiptsFolderName = @"App Store Receipts";

// ---

NSString* const BSFeatureManagerErrorDomain = @"BSFeatureManagerErrorDomain";

// ---

NSString* const BSFeatureValidationNotification = @"BSFEatureValidationNotification";
NSString* const BSFeatureIDKey = @"BSFeatureIDKey";
NSString* const BSFeatureValidKey = @"BSFeatureValidKey";

@implementation BSFeatureManager {
    NSCondition* _startupVerifyCondition;
}



#pragma mark Strategy Methods

-(void) validateFeature:(NSString*) featureID purchaseInteractionOption:(BSPurchaseInteractionOption)userInteractionPermitted completionHandler:(void(^)(BOOL featureValid)) completionHandler;
{
    BSDebugLog(@"Class %@ should implement method.",[self class]);
    completionHandler(NO);
}


-(BOOL) hasOptionalFeatures
{
    return NO;
}


-(void) restorePurchases
{
    BSDebugLog(@"Class %@ should implement method.",[self class]);
}


#pragma mark Startup Verification Methods

-(void) startupVerifyStart
{
    @synchronized(self) {
        if (_startupVerifyCondition) {
            BSDebugLog(@"Verification already started.");
            return;
        }
        NSCondition* startupVerifyCondition = [NSCondition new];
        startupVerifyCondition.name = @"Startup Verification";
        _startupVerifyCondition = startupVerifyCondition;
    }
    
    /// --- expiry date check
#ifdef BETA_VERSION
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        NSDate* buildDate = [NSDate dateWithFuzzyString:[NSString stringWithFormat:@"%s %s",__DATE__,__TIME__]];
        // expire two weeks from build date
        NSDate* expiryDate = [buildDate dateByAddingTimeInterval:14 * 24 * 3600];
        BOOL expired = !expiryDate || [expiryDate timeIntervalSinceNow] <= 0;
        
        // NSString* appName = infoDictionary[BSAppD]
        id<BSAppDelegate> appDelegate = BSGetAppDelegate();
        NSString* appDisplayName = [appDelegate appDisplayName];
        NSString* alertMessage = [NSString stringWithFormat:NSLocalizedString(@"%@ Beta", @"Expiry Date"),appDisplayName];
        if (!expired) {
            NSString* alertDefaultButtonTitle = NSLocalizedString(@"I Understand",@"Expiry date");
            NSString* alertInformativeTextFormat = NSLocalizedString(@"This beta version will expire on %@", @"Expiry date");
#if TARGET_OS_IPHONE
            UIAlertView* alert = [[UIAlertView alloc] initWithTitle:alertMessage message:[NSString stringWithFormat:alertInformativeTextFormat,expiryDate] delegate:nil cancelButtonTitle:alertDefaultButtonTitle otherButtonTitles:nil, nil];
            (void)[[BSAlertViewDelegateBlock alloc] initWithAlertView:alert];
            [alert show];
#else
            NSAlert* alert = [NSAlert alertWithMessageText:alertMessage defaultButton:alertDefaultButtonTitle alternateButton:nil otherButton:nil informativeTextWithFormat:alertInformativeTextFormat,expiryDate];
            [alert runModal];
#endif
        } else {
            NSString* webURL = [appDelegate appProductURLString];
            NSString* openWebsiteButtonTitle = NSLocalizedString(@"Open Website",@"Expiry date");
            NSString* buyButtonTitle = [NSString stringWithFormat:NSLocalizedString(@"Buy %@", @"Expiry Notice"),appDisplayName];
            NSString* alertInformativeTextFormat = NSLocalizedString(@"This beta version have expired. Please download a more recent version.", @"Expiry date");
#if TARGET_OS_IPHONE
            UIAlertView* alert = [[UIAlertView alloc] initWithTitle:alertMessage message:alertInformativeTextFormat delegate:nil cancelButtonTitle:openWebsiteButtonTitle otherButtonTitles:buyButtonTitle, nil];
            BSAlertViewDelegateBlock* delegate = [[BSAlertViewDelegateBlock alloc] initWithAlertView:alert];
            delegate.didDismissWithButtonIndexBlock = ^(UIAlertView* av,NSInteger buttonIndex) {
                if (buttonIndex == av.firstOtherButtonIndex) {
                    [appDelegate showAppPurchaseScreen:nil];
                } else {
                    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:webURL]];
                }
            };
#else
            NSAlert* alert = [NSAlert alertWithMessageText:alertMessage defaultButton:openWebsiteButtonTitle alternateButton:buyButtonTitle otherButton:nil informativeTextWithFormat:alertInformativeTextFormat,nil];
            switch ([alert runModal]) {
                case NSAlertDefaultReturn:
                    [[NSWorkspace sharedWorkspace] openURL:[NSURL URLWithString:webURL]];
                    [[NSApplication sharedApplication] terminate:self];
                    break;
                case NSAlertAlternateReturn:
                    [appDelegate showAppPurchaseScreen:nil];
                    break;
                default:
                    break;
            }
#endif
        }
    }];
#endif // BETA_VERSION

}


-(void)startupVerifyWait
{
    NSCondition* startupVerifyCondition;
    BSDebugLog(@"Getting condition.");
    @synchronized(self) {
        startupVerifyCondition = _startupVerifyCondition;
    }
    
    BSDebugLog(@"Waiting for startup verify completion.");
    if (startupVerifyCondition) {
        [startupVerifyCondition lock];
            while (_startupVerifyCondition) {
                [startupVerifyCondition wait];
            }
        [startupVerifyCondition unlock];
    }
    BSDebugLog(@"Completed waiting for startup verify.");

}

-(void) startupVerifyDone
{
    NSCondition* startupVerifyCondition;
    BSDebugLog(@"Getting condition.");
    @synchronized(self) {
        startupVerifyCondition = _startupVerifyCondition;
        if (!startupVerifyCondition) {
            BSDebugLog(@"Startup verification already completed.");
            return;
        }
        _startupVerifyCondition = nil;
    }
    BSDebugLog(@"Broadcasting startup verify condition.");
    [startupVerifyCondition broadcast];
    BSDebugLog(@"Broadcast startup verify condition completed.");
}

#pragma mark Singleton Management


BSFeatureManager* BSFeatureManagerDefaultInstance = nil;

+(BSFeatureManager *)defaultInstance
{
    return BSFeatureManagerDefaultInstance;
}


+(void)setDefaultInstance:(BSFeatureManager *)instance
{
    @synchronized(self) {
        if(!BSFeatureManagerDefaultInstance) {
            BSFeatureManagerDefaultInstance = instance;
        } else {
            BSErrorLog(@"Feature manager already set to class: %@",[BSFeatureManagerDefaultInstance class]);
        }
    }
}

#pragma mark Property Access

@synthesize enabledFeatures = _enabledFeatures;

-(NSMutableSet *)enabledFeatures
{
    if (!_enabledFeatures) {
        _enabledFeatures = [NSMutableSet new];
    }
    return _enabledFeatures;
}

@end
