//
//  BSPangaturKeluwihanGladi.h
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 02-05-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//
#import <Foundation/Foundation.h>
#import "FoundationAdditions.h"
#import "JSONSupport.h"
#import "ScuttlebuttLicense.h"

#include "../External/AquaticPrime/Source/CoreFoundation/AquaticPrime.c"

#include "BSPangaturKeluwihan.m"

static BOOL BSFMIsBetaVersionValid(NSDate** returnExpiryDate)
{
    NSDate* buildDate = [NSDate dateWithFuzzyString:[NSString stringWithFormat:@"%s %s",__DATE__,__TIME__]];
    // expire two weeks from build date
    NSDate* expiryDate = [buildDate dateByAddingTimeInterval:14 * 24 * 3600];
    if (returnExpiryDate) {
        *returnExpiryDate = expiryDate;
    }
    return !expiryDate || [expiryDate timeIntervalSinceNow] <= 0;
}

void BSFMStartupVerify(NSArray* allOptionalFeatureIdentifiers)
{
    dispatch_async(BSFMGetBackgroundQueue(), ^{
        NSDate* expiryDate = nil;
        if (BSFMIsBetaVersionValid(&expiryDate)) {
            dispatch_async(dispatch_get_main_queue(), ^{
                NSString* webURL = @"http://scuttlebuttapp.com";
                NSAlert* alert = [NSAlert alertWithMessageText:NSLocalizedString(@"Scuttlebutt Beta", @"Expiry Date") defaultButton:NSLocalizedString(@"Open Website",@"Expiry date") alternateButton:NSLocalizedString(@"Buy Scuttlebutt", @"Expiry Notice") otherButton:nil informativeTextWithFormat:NSLocalizedString(@"This beta version have expired. Please download a more recent version from %@", @"Expiry date"),webURL];
                switch ([alert runModal]) {
                    case NSAlertDefaultReturn:
                        [[NSWorkspace sharedWorkspace] openURL:[NSURL URLWithString:webURL]];
                        [[NSApplication sharedApplication] terminate:[NSNull null]];
                        break;
                    case NSAlertAlternateReturn:
                        BSLicenseShowPurchaseWindow();
                        break;
                    default:
                        break;
                }
            });
        } else {
            dispatch_async(dispatch_get_main_queue(), ^{
                NSAlert* alert = [NSAlert alertWithMessageText:NSLocalizedString(@"Scuttlebutt Beta", @"Expiry Date") defaultButton:NSLocalizedString(@"I Understand",@"Expiry date") alternateButton:nil otherButton:nil informativeTextWithFormat:NSLocalizedString(@"This beta version will expire on %@", @"Expiry date"),expiryDate];
                [alert runModal];
            });
        }
    });
}


void BSFMValidateFeature(NSString* featureID,BSFMPurchaseInteractionOption interactionOption,void(^completionHandler)(BOOL enabled) )
{
    dispatch_async(dispatch_get_main_queue(), ^{
        if (completionHandler) {
            completionHandler(YES);
        }
    });
}
