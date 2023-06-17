#ifdef __OBJC__
#import <UIKit/UIKit.h>
#else
#ifndef FOUNDATION_EXPORT
#if defined(__cplusplus)
#define FOUNDATION_EXPORT extern "C"
#else
#define FOUNDATION_EXPORT extern
#endif
#endif
#endif

#import "DeepMutableCopy.h"
#import "ICUTemplateMatcher.h"
#import "MGTemplateEngine.h"
#import "MGTemplateFilter.h"
#import "MGTemplateMarker.h"
#import "MGTemplateStandardFilters.h"
#import "MGTemplateStandardMarkers.h"
#import "NSArray_DeepMutableCopy.h"
#import "NSDictionary_DeepMutableCopy.h"

FOUNDATION_EXPORT double MGTemplateEngineVersionNumber;
FOUNDATION_EXPORT const unsigned char MGTemplateEngineVersionString[];

