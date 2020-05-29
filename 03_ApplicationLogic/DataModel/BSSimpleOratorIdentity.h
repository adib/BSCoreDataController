//
//  BSSimpleOratorIdentity.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 26/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "BSOratorIdentity.h"

NS_ASSUME_NONNULL_BEGIN

@interface BSSimpleOratorIdentity : NSObject<BSOratorIdentity>

-(instancetype) initWithOratorName:(NSString* _Nullable) name unifiedContactIdentifier:(NSString* _Nullable) contactIdentifier;
@end

NS_ASSUME_NONNULL_END
