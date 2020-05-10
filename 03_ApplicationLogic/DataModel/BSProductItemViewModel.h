//
//  BSProductViewModel.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 10/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>


typedef enum {
    BSProductPriceDisplayModePriceString,
    BSProductPriceDisplayModePriceStringStrikethrough,
    BSProductPriceDisplayModeCheckmark
} BSProductPriceDisplayMode;



NS_ASSUME_NONNULL_BEGIN

@interface BSProductItemViewModel : NSObject

-(instancetype) initWithProductIdentifier:(NSString*) productIdentifier;


@property (nonatomic, strong, readonly) NSString* productIdentifier;

@property (nonatomic, strong) NSString* productTitle;

@property (nonatomic, strong) NSString* productDescription;

@property (nonatomic, strong, nullable) NSString* productPrice;

@property (nonatomic) BSProductPriceDisplayMode priceDisplayMode;

@end

NS_ASSUME_NONNULL_END
