//
//  SynthesizeSingleton.h
//  Resonate
//
//  Created by Sasmito Adibowo on 16-11-11.
//  Copyright (c) 2011 Basil Salad Software. All rights reserved.
//

#if !__has_feature(objc_arc)
#error Need automatic reference counting to compile this.
#endif



#define DECLARE_SIMPLE_SINGLETON_FOR_CLASS(classname)	\
\
@interface classname (SimpleSingleton)					\
+ (instancetype) defaultInstance;							\
@end

#define SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(classname) \
\
@implementation classname (SimpleSingleton) \
\
+ (instancetype)defaultInstance { \
static classname *classInstance = nil; \
static dispatch_once_t classInstanceDispatch = 0; \
dispatch_once(&classInstanceDispatch, ^{    \
classInstance = [self new]; \
}); \
\
return classInstance; \
} \
@end
