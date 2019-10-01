//
//  BSHumanInterfaceParameter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 29-06-13.
//
//
#import "FoundationAdditionsMacros.h"
#import "FoundationAdditions.h"
#import "BSUserInterfaceDefaults.h"


// ---

@interface BSUserInterfaceDefaults ()

@property (nonatomic,strong) NSMutableDictionary* parameterValues;
@property (nonatomic,strong,readonly) NSDictionary* layoutMetrics;

@end


// BEGIN: color category
#if TARGET_OS_IPHONE
@interface UIColor (BSHumanInterfaceParameter)
#else
@interface NSColor (BSHumanInterfaceParameter)
#endif
+(instancetype) BSUserInterfaceDefaults_colorWithParameterValue:(id) value;
@end
// END: color category


// ---

@implementation BSUserInterfaceDefaults

#pragma mark Notification Handlers

#if TARGET_OS_IPHONE
-(void) applicationDidReceiveMemoryWarning:(NSNotification*) notification
{
    _layoutMetrics = nil;
    _parameterValues = nil;
}
#endif // TARGET_OS_IPHONE

#pragma mark Property Access

-(id) objectForKeyedSubscript:(NSString*) key
{
    NSMutableDictionary* parameterValues = self.parameterValues;
    id value = parameterValues[key];
    if (value) {
        if ([key hasSuffix:@"Color"]) {
            Class colorClass;
#if TARGET_OS_IPHONE
            colorClass = [UIColor class];
#else
            colorClass = [NSColor class];
#endif
            if (![value isKindOfClass:colorClass]) {
                value = [colorClass BSUserInterfaceDefaults_colorWithParameterValue:value];
                if (value) {
                    parameterValues[key] = value;
                } else {
                    DDLogDebug(@"Unable to create color object for key %@ value %@",key,value);
                }
            }
        } else if([key hasSuffix:@"Rect"] && [value isKindOfClass:[NSString class]]) {
#if TARGET_OS_IPHONE
            value = [NSValue valueWithCGRect:CGRectFromString(value)];
#else
            value = [NSValue valueWithRect:NSRectFromString(value)];
#endif
            parameterValues[key] = value;
        } else if([key hasSuffix:@"Size"] && [value isKindOfClass:[NSString class]]) {
#if TARGET_OS_IPHONE
            value = [NSValue valueWithCGSize:CGSizeFromString(value)];
#else
            value = [NSValue valueWithSize:NSSizeFromString(value)];
#endif
            parameterValues[key] = value;
        } else if([key hasSuffix:@"Font"]) {
            if ([value isKindOfClass:[NSString class]]) {
#if TARGET_OS_IPHONE
                value = [UIFont fontWithName:value size:[UIFont systemFontSize]];
#else
                value = [NSFont fontWithName:value size:[NSFont systemFontSize]];
#endif
                parameterValues[key] = value;
            } else if([value isKindOfClass:[NSDictionary class]]) {
                NSString* fontName = value[@"name"];
                id size = value[@"size"];
                CGFloat fontSize;
                if (size) {
                    fontSize = [size floatValue];
                } else {
#if TARGET_OS_IPHONE
                    fontSize = [UIFont systemFontSize];
#else
                    fontSize = [NSFont systemFontSize];
#endif
                }
#if TARGET_OS_IPHONE
                value = [UIFont fontWithName:fontName size:fontSize];
#else
                value = [NSFont fontWithName:fontName size:fontSize];
#endif
                parameterValues[key] = value;
            }
        }
    }
    return value;
}

- (void)setObject:(id)obj forKeyedSubscript:(id<NSCopying>)key
{
    NSMutableDictionary* parameterValues = self.parameterValues;
    parameterValues[key] = obj;
}

-(NSMutableDictionary *)parameterValues
{
    if (!_parameterValues) {
        _parameterValues = [NSMutableDictionary new];
        
        void (^loadEntriesFromResource)(NSString*) = ^(NSString* resourceName){
            NSBundle* mainBundle = [NSBundle mainBundle];
            NSURL* path = [mainBundle URLForResource:resourceName withExtension:@"plist"];
            NSDictionary* entries = [NSDictionary dictionaryWithContentsOfURL:path];
            if (entries) {
                [self->_parameterValues addEntriesFromDictionary:entries];
            }
        };
        loadEntriesFromResource(@"BSUserInterfaceDefaults");
#if TARGET_OS_IPHONE
        loadEntriesFromResource(@"BSUserInterfaceDefaults-iOS");
        if ([UIDevice currentDevice].userInterfaceIdiom == UIUserInterfaceIdiomPad) {
            loadEntriesFromResource(@"BSUserInterfaceDefaults-iPad");
        }
        if (@available(iOS 13,*)) {
            const CGFloat backgroundColorAlpha = 0.5;
            const CGFloat darkColorAlpha = 0.1;
            
            _parameterValues[@"tintColor"] = [UIColor colorNamed:@"BSTintColor"];
            _parameterValues[@"defaultButtonBackgroundColor"] = [UIColor tertiarySystemFillColor];
            _parameterValues[@"defaultBackgroundColor"] = [UIColor systemBackgroundColor];
            _parameterValues[@"defaultTextColor"] = [UIColor labelColor];
            
            UIColor* greenColor = [UIColor systemGreenColor];
            UIColor* yellowColor = [UIColor systemYellowColor];
            UIColor* redColor = [UIColor systemRedColor];
            
            _parameterValues[@"timerIndicatorGreenTextColor"] = greenColor;
            _parameterValues[@"timerIndicatorGreenBackgroundColor"] = [greenColor colorWithAlphaComponent:backgroundColorAlpha];
            _parameterValues[@"timerIndicatorDarkGreenBackgroundColor"] = [greenColor colorWithAlphaComponent:darkColorAlpha];
            
            _parameterValues[@"timerIndicatorYellowTextColor"] = yellowColor;
            _parameterValues[@"timerIndicatorYellowBackgroundColor"] = [yellowColor colorWithAlphaComponent:backgroundColorAlpha];
            _parameterValues[@"timerIndicatorDarkYellowBackgroundColor"] = [yellowColor colorWithAlphaComponent:darkColorAlpha];
            
            _parameterValues[@"timerIndicatorRedTextColor"] = redColor;
            _parameterValues[@"timerIndicatorRedBackgroundColor"] = [redColor colorWithAlphaComponent:backgroundColorAlpha];
            _parameterValues[@"timerIndicatorDarkRedBackgroundColor"] = [redColor colorWithAlphaComponent:darkColorAlpha];

        }
#else
        loadEntriesFromResource(@"BSUserInterfaceDefaults-OSX");
        
        if (@available(macOS 10.14, *)) {
            const CGFloat darkColorAlpha = 0.1;
            
            NSColor* greenColor = [NSColor systemGreenColor];
            NSColor* greenTextColor = [greenColor colorWithSystemEffect:NSColorSystemEffectDeepPressed];
            NSColor* greenBackgroundColor = greenColor;
            NSColor* greenDarkBackgroundColor = [greenBackgroundColor colorWithAlphaComponent:darkColorAlpha];
            _parameterValues[@"timerIndicatorGreenTextColor"] = greenTextColor;
            _parameterValues[@"timerIndicatorGreenBackgroundColor"] = greenBackgroundColor;
            _parameterValues[@"timerIndicatorDarkGreenBackgroundColor"] = greenDarkBackgroundColor;
            
            NSColor* yellowColor = [NSColor systemYellowColor];
            NSColor* yellowTextColor = [yellowColor colorWithSystemEffect:NSColorSystemEffectDeepPressed];
            NSColor* yellowBackgroundColor = yellowColor;
            NSColor* yellowDarkBackgroundColor = [yellowBackgroundColor colorWithAlphaComponent:darkColorAlpha];
            _parameterValues[@"timerIndicatorYellowTextColor"] = yellowTextColor;
            _parameterValues[@"timerIndicatorYellowBackgroundColor"] = yellowBackgroundColor;
            _parameterValues[@"timerIndicatorDarkYellowBackgroundColor"] = yellowDarkBackgroundColor;
            
            NSColor* redColor = [NSColor systemRedColor];
            NSColor* redTextColor = [redColor colorWithSystemEffect:NSColorSystemEffectDeepPressed];
            NSColor* redBackgroundColor = redColor;
            NSColor* redDarkBackgroundColor = [redBackgroundColor colorWithAlphaComponent:darkColorAlpha];
            _parameterValues[@"timerIndicatorRedTextColor"] = redTextColor;
            _parameterValues[@"timerIndicatorRedBackgroundColor"] = redBackgroundColor;
            _parameterValues[@"timerIndicatorDarkRedBackgroundColor"] = redDarkBackgroundColor;
        }
#endif
    }
    return _parameterValues;
}

@synthesize layoutMetrics = _layoutMetrics;

-(NSDictionary *)layoutMetrics
{
    if (!_layoutMetrics) {
        NSMutableDictionary* parameterValues = self.parameterValues;
        NSMutableDictionary* metrics = [NSMutableDictionary dictionaryWithCapacity:parameterValues.count];
        [parameterValues enumerateKeysAndObjectsUsingBlock:^(NSString* key, id value, BOOL *stop) {
            if ([key hasSuffix:@"Metric"] || [key hasSuffix:@"Priority"] || [key hasSuffix:@"Multiplier"]) {
                metrics[key] = value;
            }
        }];
        _layoutMetrics = [metrics copy];
    }
    return _layoutMetrics;
}

#pragma mark NSObject

-(id)init
{
    if (self = [super init]) {
#if TARGET_OS_IPHONE
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:self selector:@selector(applicationDidReceiveMemoryWarning:) name:UIApplicationDidReceiveMemoryWarningNotification object:nil];
#endif //TARGET_OS_IPHONE
    }
    return self;
}


-(void)dealloc
{
#if TARGET_OS_IPHONE
    [[NSNotificationCenter defaultCenter] removeObserver:self];
#endif // TARGET_OS_IPHONE
}

@end

SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(BSUserInterfaceDefaults)

// ---

int32_t BSScanRGBHexColorValue(NSString* colorString)
{
    int32_t rgbaValue = 0x000000FF; // set opaque black as default
    unsigned hexInt = rgbaValue;
    NSScanner* scanner = [NSScanner scannerWithString:colorString];
    [scanner setScanLocation:1];
    if ([scanner scanHexInt:&hexInt]) {
        if (colorString.length == 7) {
            // rgb value -- add opaque alpha
            rgbaValue = (hexInt << 8) | 0xFF;
        } else {
            rgbaValue = (int32_t) hexInt;
        }
    }
    return rgbaValue;
    
}

#if TARGET_OS_IPHONE
@implementation UIColor (BSHumanInterfaceParameter)
#else
@implementation NSColor (BSHumanInterfaceParameter)
#endif

+(instancetype) BSUserInterfaceDefaults_colorWithParameterValue:(id) value
{
    if ([value isKindOfClass:[NSString class]]) {
        NSString* colorString = value;
        if ([colorString hasPrefix:@"#"]) {
            int32_t rgbaValue = BSScanRGBHexColorValue(colorString);
            // #RRGGBBAA
            CGFloat red = (float)((rgbaValue >> 24) & 0xFF) / 0xFF;
            CGFloat green = (float)((rgbaValue >> 16) & 0xFF) / 0xFF;
            CGFloat blue = (float)((rgbaValue >> 8) & 0xFF) / 0xFF;
            CGFloat alpha = (float)(rgbaValue  & 0xFF) / 0xFF;
#if TARGET_OS_IPHONE
            return [self colorWithRed:red green:green blue:blue alpha:alpha];
#else
            return [self colorWithDeviceRed:red green:green blue:blue alpha:alpha];
#endif
        }
    }
    return nil;
}

@end // Color category
