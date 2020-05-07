//
//  BSOratorIdentity.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 26/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@protocol BSOratorIdentity

@property (nonatomic, readonly, nullable) NSString* oratorName;
@property (nonatomic, readonly, nullable) NSString* unifiedContactIdentifier;

@end

NS_ASSUME_NONNULL_END
