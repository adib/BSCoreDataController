//
//  BSPangaturKeluwihan_Mahir.m
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 29-04-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//
#import <Foundation/Foundation.h>
#import "ScuttlebuttConstants.h"

#import "BSPangaturKeluwihanMahir.h"

#import "BSYammerContext.h"
#import "BSYammerNetwork.h"

#include "../External/AquaticPrime/Source/CoreFoundation/AquaticPrime.c"
#include "ScuttlebuttLicense.m"
#include "BSPangaturKeluwihan.m"

@interface BSFMFeatureManager : NSObject

@end


DECLARE_SIMPLE_SINGLETON_FOR_CLASS(BSFMFeatureManager)


void BSFMStartupVerify(NSArray* allOptionalFeatureIdentifiers)
{
    // Instantiate the feature manager.
    [BSFMFeatureManager defaultInstance];
}


void BSFMValidateFeature(NSString* featureID,BSFMPurchaseInteractionOption interactionOption,void(^completionHandler)(BOOL enabled) )
{
    static NSSet* proPackage;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        proPackage = [NSSet setWithObjects:BSFMBasicLicenseProductID,BSScuttlebuttInAppMultiAccountProductID,BSScuttlebuttInAppDeveloperConsoleProductID,nil];
    });

    void(^enableProPackage)() = ^{
        for (NSString* productID in proPackage) {
            BSFMEnableFeature(productID,YES);
        }
        if (completionHandler) {
            dispatch_async(dispatch_get_main_queue(),^{
                completionHandler(YES);
            });
        }
    };
    
    BOOL __block displayingLicenseModal = NO;
    void (^runModalAlert)(NSAlert*) = ^(NSAlert* alert) {
        if (!displayingLicenseModal) {
            displayingLicenseModal = YES;
            switch ([alert runModal]) {
                case NSAlertDefaultReturn:
                    BSLicenseShowPurchaseWindow();
                    break;
                case NSAlertAlternateReturn:
                    [[NSApplication sharedApplication] terminate:nil];
                    break;
            }
            displayingLicenseModal = NO;
        }
    };
    static NSTimeInterval lastCheckTime = 0;
    static int trialRemainingDays = 0;
    dispatch_queue_t backgroundQueue = BSFMGetBackgroundQueue();
    dispatch_async(backgroundQueue,^{
        NSMutableSet* enabledFeatures = BSFMGetEnabledFeatures();
        if([enabledFeatures containsObject:featureID]) {
            // already enabled
            if(completionHandler) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    completionHandler(YES);
                });
            }
            // TODO: randomly re-verifies the licenses.
            return;
        }
        if ([proPackage containsObject:featureID]) {            
            // -- check license file
            NSDictionary* licenseInfo = BSScuttlebuttVerifyLicenseFile(BSScuttlebuttGetLicenseFileLocation());
            if (licenseInfo) {
                NSDate* expiryDate = BSScuttlebuttExpiryDate(licenseInfo);
                if (expiryDate && [expiryDate timeIntervalSinceNow] < 0) {
                    if (interactionOption != BSFMPurchaseInteractionOptionNone) {
                        dispatch_async(dispatch_get_main_queue(),^{
                            NSAlert* alert = [NSAlert alertWithMessageText:NSLocalizedString(@"License Expired", @"License Expired") defaultButton:NSLocalizedString(@"Buy", @"Trial expired") alternateButton:NSLocalizedString(@"Quit",@"Trial expired") otherButton:nil informativeTextWithFormat:NSLocalizedString(@"Your license have expired. Please purchase Scuttlebutt for a perpetual license.", @"License Expired")];
                            runModalAlert(alert);
                            if (completionHandler) {
                                completionHandler(NO);
                            }
                        });
                    } else {
                        if (completionHandler) {
                            dispatch_async(dispatch_get_main_queue(),^{
                                completionHandler(NO);
                            });
                        }
                    }
                    return;
                } else {
                    enableProPackage();
                    return;
                }
            }
            
            // -- unlicensed. check trial period
            NSTimeInterval now = [NSDate timeIntervalSinceReferenceDate];
            if ((now - lastCheckTime) >= 12 * 3600) {
                // just run the check only once every half day since checking this involves disk I/O
                trialRemainingDays = BSScuttlebuttTrialRemainingDays();
                lastCheckTime = now;
            }
            void(^notifyTrialRemainingDays)() = ^{
                NSDictionary* trialInfoDictionary = @{BSTrialRemainingDaysKey : @(trialRemainingDays)};
                NSNotification* notification = [NSNotification notificationWithName:BSTrialStatusNotification object:[NSNull null] userInfo:trialInfoDictionary];
                dispatch_async(dispatch_get_main_queue(), ^{
                    [[NSNotificationCenter defaultCenter] postNotification:notification];
                });
            };
            if(trialRemainingDays > 0) {
                if (interactionOption != BSFMPurchaseInteractionOptionNone) {
                    dispatch_async(dispatch_get_main_queue(),^{
                        if (trialRemainingDays <= 1) {
                            NSAlert* alert = [NSAlert alertWithMessageText:NSLocalizedString(@"Trial Period Almost Over", @"Trial expired") defaultButton:NSLocalizedString(@"Buy Now", @"Trial expired") alternateButton:NSLocalizedString(@"Quit",@"Trial expired") otherButton:NSLocalizedString(@"Buy Later", @"Trial expired") informativeTextWithFormat:NSLocalizedString(@"Your free trial period expires today. Please purchase Scuttlebutt to continue its use.", @"Trial expired")];
                            runModalAlert(alert);
                        } else if (trialRemainingDays <= 7) {
                            NSAlert* alert = [NSAlert alertWithMessageText:NSLocalizedString(@"Trial Period Almost Over", @"Trial expired") defaultButton:NSLocalizedString(@"Buy Now", @"Trial expired") alternateButton:NSLocalizedString(@"Quit",@"Trial expired") otherButton:NSLocalizedString(@"Buy Later", @"Trial expired") informativeTextWithFormat:NSLocalizedString(@"Your free trial period will expire in %d days. Please purchase Scuttlebutt to continue its use.", @"Trial expired"),trialRemainingDays];
                            runModalAlert(alert);
                        }
                    });
                }
                // maybe we don't just enable the feature but keep on checking it.
                notifyTrialRemainingDays();
                if (completionHandler) {
                    dispatch_async(dispatch_get_main_queue(),^{
                        completionHandler(YES);
                    });
                }
                return;
            } else {
                notifyTrialRemainingDays();
                // trial period elapsed.
                if (interactionOption != BSFMPurchaseInteractionOptionNone) {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSAlert* alert = [NSAlert alertWithMessageText:NSLocalizedString(@"Trial Period Ended", @"Trial expired") defaultButton:NSLocalizedString(@"Buy", @"Trial expired") alternateButton:NSLocalizedString(@"Quit",@"Trial expired") otherButton:nil informativeTextWithFormat:NSLocalizedString(@"Your free trial period have elapsed. Please purchase Scuttlebutt to continue its use.", @"Trial expired")];
                        runModalAlert(alert);
                        if(completionHandler) {
                            completionHandler(NO);
                        }
                    });
                } else {
                    if (completionHandler) {
                        dispatch_async(dispatch_get_main_queue(),^{
                            completionHandler(NO);
                        });
                    }
                }
                return;
            }
        }
        
        // return to caller.
        if (completionHandler) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completionHandler(NO);
            });
        }
    });
    
    // validate code signature
    /*
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_LOW, 0), ^{
        // TODO: validate code signature and crash some time in the future if code is cracked.
    });
     */
}

@implementation BSFMFeatureManager

-(id) init
{
    if (self = [super init]) {
        
    }
    return self;
}

-(void) dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


#pragma mark Notification Handlers


@end

SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(BSFMFeatureManager)

