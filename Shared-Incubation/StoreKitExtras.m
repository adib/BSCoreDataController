//
//  StoreKitExtras.m
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 12-05-13.
//  Copyright (c) 2013 Basil Salad Software. All rights reserved.
//
#import <StoreKit/StoreKit.h>
#import "StoreKitExtras.h"


@implementation SKProduct (StoreKitExtras)

-(NSString *)localizedPrice
{
    NSNumberFormatter *numberFormatter = [[NSNumberFormatter alloc] init];
    [numberFormatter setFormatterBehavior:NSNumberFormatterBehavior10_4];
    [numberFormatter setNumberStyle:NSNumberFormatterCurrencyStyle];
    [numberFormatter setLocale:self.priceLocale];
    NSString *formattedString = [numberFormatter stringFromNumber:self.price];
    return formattedString;
}

@end