//
//  StoreKitExtras.h
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 12-05-13.
//  Copyright (c) 2013 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <StoreKit/StoreKit.h>
// ---

@interface SKProduct (StoreKitExtras)

-(NSString*) localizedPrice;


@end