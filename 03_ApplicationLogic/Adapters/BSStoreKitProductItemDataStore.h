//
//  BSStoreKitProductItemDataStore.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 16/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <StoreKit/StoreKit.h>

#import "BSProductItemInteractor.h"

NS_ASSUME_NONNULL_BEGIN

@interface BSStoreKitProductItemDataStore : NSObject<BSProductItemDataStore>

@end


@interface SKProduct(BSStoreKitProductItemDataStore)<BSProductItemMaster>

@end

NS_ASSUME_NONNULL_END
