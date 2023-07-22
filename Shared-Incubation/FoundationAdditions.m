//
//  FoundationAdditions.m
//  Resonate
//
//  Created by Sasmito Adibowo on 16-11-11.
//  Copyright (c) 2011 Basil Salad Software. All rights reserved.
//

#import <CommonCrypto/CommonDigest.h>
#import <CocoaLumberjack/CocoaLumberjack.h>

#import "FoundationAdditionsMacros.h"
#import "FoundationAdditions.h"
//#import "OAuth+Additions.h"

#if !__has_feature(objc_arc)
#error Need automatic reference counting to compile this.
#endif

NSString* const BSErrorImageIconKey = @"com.basilsalad.BSErrorImageIconKey";

NSString* const BSDocumentKey = @"com.basilsalad.BSDocumentKey";


SYNTHESIZE_SIMPLE_SINGLETON_FOR_CLASS(NSOperationQueue)

@implementation NSObject (FoundationAdditions)


-(NSComparisonResult) compare:(id) other withSortDescriptors:(NSArray*) sortDescriptors
{
    if (!sortDescriptors || sortDescriptors.count == 0) {
        NSException* ex = [NSException exceptionWithName:@"IllegalArgumentException" reason:@"argument sortDescriptors must contain at least one element" userInfo:nil];
        [ex raise];
    }
    
    NSComparisonResult lastComparisonResult = NSOrderedSame;
    for (NSSortDescriptor* sortDescriptor in sortDescriptors) {
        lastComparisonResult = [sortDescriptor compareObject:self toObject:other];
        if (lastComparisonResult != NSOrderedSame) {
            break;
        }
    }
    return lastComparisonResult;
}


@end

@implementation NSOperationQueue (FoundationAdditions)


+(NSOperationQueue*) callbackQueue {
    NSOperationQueue* queue = [self currentQueue];
    if (!queue) {
        queue = [self mainQueue];
    }
    return queue;
}


- (void)performBlock:(void (^)(void))block
{
    if ([[self class] currentQueue] == self) {
        @autoreleasepool {
            block();
        }
    } else {
        [self addOperationWithBlock:block];
    }
}

@end


void BSRunBlockInMainThreadAndWait(void (^block)(void))
{
    if ([NSThread isMainThread]) {
        @autoreleasepool {
            block();
        }
    } else {
        dispatch_sync(dispatch_get_main_queue(), block);
    }
}



@implementation NSArray (FoundationAdditions)

-(id) objectAtCheckedIndex:(NSUInteger) index {
	if(index >= self.count) {
		return nil;
	} else {
		id result =  [self objectAtIndex:index];
		return result == [NSNull null] ? nil : result;
	}
}


@end

@implementation NSMutableArray (FoundationAdditions)


-(void) setObject:(id) object atCheckedIndex:(NSUInteger) index {
	NSNull* null = [NSNull null];
	if (!object) {
		object = null;
	}
	
	NSUInteger count = self.count;
	if (index < count) {
		[self replaceObjectAtIndex:index withObject:object];
	} else {
		if (index > count) {
			NSUInteger delta = index - count;
			for (NSUInteger i=0; i<delta;i++) {
				[self addObject:null];
			}
		}
		[self addObject:object];
	}
}

@end


@implementation  NSMutableArray (Queueing)

- (void)enqueue:(id)object
{
    [self insertObject:object atIndex:0];
}

- (id)dequeue
{
    id obj = [self lastObject];
    if (obj) {
        [self removeLastObject];
    }
    return obj;
}

@end

@implementation NSSet (FoundationAdditions)

-(id) deepMutableCopy
{
    NSMutableSet* copy = [NSMutableSet setWithCapacity:self.count];
    for (id obj in self) {
        id objCopy = nil;
        if ([obj respondsToSelector:@selector(deepMutableCopy)]) {
            objCopy = [obj deepMutableCopy];
        } else if([obj conformsToProtocol:@protocol(NSMutableCopying)]) {
            objCopy = [obj mutableCopyWithZone:nil];
        } else if([obj conformsToProtocol:@protocol(NSCopying)]) {
            objCopy = [obj copyWithZone:nil];
        }
        // last resort
        if (!objCopy) {
            objCopy = obj;
        }
        
        [copy addObject:objCopy];
    }
    return copy;
}


@end

@implementation NSMutableDictionary (FoundationAdditions)


-(void) copyValueFrom:(NSDictionary*) other forKey:(NSString*) key
{
	[self setValue:[other valueForKey:key] forKey:key];
}

- (void)setObjectIfNotNil:(id)anObject forKey:(id)aKey
{
	if (anObject && aKey) {
		[self setObject:anObject forKey:aKey];
	}
}


@end


@implementation NSDictionary (FoundationAdditions)
/*
-(NSString*) asURLEncodedString {
    const Class STRING_CLASS = [NSString class];
    
    NSString* (^convertToString)(NSObject*) = ^(NSObject* obj) {
        if ([obj isKindOfClass:STRING_CLASS]) {
            return (NSString*) obj;
        } else if([obj respondsToSelector:@selector(stringValue)]) {
            return [(id)obj stringValue];
        }
        return [obj description];
    };
    
    // estimate each key-value pair will be 42 characters long (including equal sign)
	NSMutableString* result = [NSMutableString stringWithCapacity:self.count * 42];
	for (NSObject* key in self) {
		NSString* keyAsString = convertToString(key);
		NSObject* value = [self objectForKey:key];
		NSString* valueAsString = convertToString(value);
		
		if (result.length > 0) {
			[result appendString:@"&"];
		} 
		[result appendFormat:@"%@=%@",[keyAsString ab_RFC3986EncodedString],[valueAsString ab_RFC3986EncodedString]];
	}
	return result;
}*/


-(id) deepMutableCopy
{
    NSMutableDictionary* copy = [NSMutableDictionary dictionaryWithCapacity:self.count];
    
    [self enumerateKeysAndObjectsUsingBlock:^(id key, id obj, BOOL *stop) {
        id objCopy = nil;
        if ([obj respondsToSelector:@selector(deepMutableCopy)]) {
            objCopy = [obj deepMutableCopy];
        } else if([obj conformsToProtocol:@protocol(NSMutableCopying)]) {
            objCopy = [obj mutableCopyWithZone:nil];
        } else if([obj conformsToProtocol:@protocol(NSCopying)]) {
            objCopy = [obj copyWithZone:nil];
        }
        // last resort
        if (!objCopy) {
            objCopy = obj;
        }
        
        copy[key] = objCopy;
    }];
    return copy;
}

@end


@implementation NSData (FoundationAdditions)

-(NSString*) hexString
{
    NSUInteger length = self.length;
    if (length == 0) {
        return nil;
    }
    const char* bytes = self.bytes;
    NSMutableString* result = [NSMutableString stringWithCapacity:length * 2];
    for(NSUInteger i=0;i<length;i++) {
        [result appendFormat:@"%02x",(unsigned) bytes[i]];
    }
    return result;
}


@end


@implementation NSString (FoundationAdditions)


/*
 
 http://discussions.apple.com/thread.jspa?threadID=1906402
 */
/*
+ (NSString*)stringWithMachineSerialNumber
{
	NSString* result = nil;
	
#if TARGET_OS_IPHONE
	result = [[UIDevice currentDevice] uniqueIdentifier];
#else
    // kIOPlatformSerialNumberKey gets reset on every device reboot since 10.6.6 So we get the network address instead.

    NSData* guidData = BSGetMACAddress();
    NSString* hexString = [guidData hexString];
    return hexString;
#endif //TARGET_OS_IPHONE
	
	return result;
}
 */


-(NSString*) stringByDeletingIllegalFileNameCharacters
{
    // http://stackoverflow.com/questions/1281576/how-to-make-an-nsstring-path-file-name-safe
    NSCharacterSet* illegalFileNameCharacters = [NSCharacterSet illegalFileNameCharacterSet];
    return [[self componentsSeparatedByCharactersInSet:illegalFileNameCharacters] componentsJoinedByString:@""];
}

-(NSData*) hashUsingSHA224
{
    NSMutableData* hashResult = [NSMutableData dataWithLength:CC_SHA224_DIGEST_LENGTH];
    const char* chars = [self UTF8String];
    if(CC_SHA224(chars, (CC_LONG) strlen(chars), hashResult.mutableBytes)) {
        return hashResult;
    }
    return nil;
}


-(NSData*) hashUsingSHA256
{
    NSMutableData* hashResult = [NSMutableData dataWithLength:CC_SHA256_DIGEST_LENGTH];
    const char* chars = [self UTF8String];
    if(CC_SHA256(chars, (CC_LONG) strlen(chars), hashResult.mutableBytes)) {
        return hashResult;
    }
    return nil;
}

@end



@implementation NSCharacterSet (FoundationAdditions)

+(NSCharacterSet*) illegalFileNameCharacterSet
{
    // According to Wikipedia <http://en.wikipedia.org/wiki/Filename> these are the common illegal characters for a file name. But really OS X only forbids ":" and "/"
    static NSCharacterSet* cs;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        cs = [NSCharacterSet characterSetWithCharactersInString:@"/\\?%*|\"<>"];
    });
    return cs;
}
@end

// ---

NSIndexSet* BSIndexSetForMergingSortedArrays(NSArray* src,NSArray* dst,NSArray* sortDescriptors)
{
    NSMutableIndexSet* results = [NSMutableIndexSet new];
    NSUInteger srcCount = src.count;
    NSUInteger dstCount = dst.count;
    
	//NSComparisonResult sortComparison = [sortDescriptor ascending] ? NSOrderedAscending : NSOrderedDescending;
    //NSComparisonResult sortComparison =
    NSUInteger srcIdx = 0,dstIdx = 0, cpyIdx = 0;
    while (srcIdx < srcCount && dstIdx < dstCount) {
        NSObject* srcObj = src[srcIdx];
        NSObject* dstObj = dst[dstIdx];
        //if([sortDescriptor compareObject:srcObj toObject:dstObj] != sortComparison ) {
        if([srcObj compare:dstObj withSortDescriptors:sortDescriptors] != NSOrderedDescending ) {

            [results addIndex:cpyIdx];
			srcIdx++;
        } else {
            dstIdx++;
        }
        cpyIdx++;
    }
    
    if (srcIdx < srcCount) {
		[results addIndexesInRange:NSMakeRange(cpyIdx,srcCount-srcIdx)];
    }
    
    return results;
}

//
//http://stackoverflow.com/questions/6338487/lowest-common-ancestor-algorithm
//
id BSLowestCommonAncestor(id node1, id node2, id (^parentOf)(id node))
{
    NSMutableArray* (^walkToRoot)(id) = ^(id aNode){
        NSMutableArray* path = [NSMutableArray new];
        while (aNode) {
            [path addObject:aNode];
            aNode = parentOf(aNode);
        }
        return path;
    };
    
    NSMutableArray* path1 = walkToRoot(node1);
    NSMutableArray* path2 = walkToRoot(node2);
    
    id oldNode = nil;
    id n1 = nil;
    id n2 = nil;
    while (n1 == n2 && path1.count > 0 && path2.count > 0) {
        oldNode = n1;
        
        n1 = [path1 lastObject];
        [path1 removeLastObject];
        
        n2 = [path2 lastObject];
        [path2 removeLastObject];
    }
    
    if (n1 == n2) {
        return n1;
    } else {
        return oldNode;
    }
}


NSAttributedString* BSNotNilAttributedString(NSAttributedString* str)
{
    if (str) {
        return str;
    } else {
        static NSAttributedString* emptyString;
        static dispatch_once_t onceToken;
        dispatch_once(&onceToken, ^{
            emptyString = [[NSAttributedString alloc] initWithString:@""];
        });
        return emptyString;
    }
}


#if !TARGET_OS_IPHONE

NSData* BSGetMACAddress(void)
{
    kern_return_t             kernResult;
    mach_port_t               master_port;
    CFMutableDictionaryRef    matchingDict;
    io_iterator_t             iterator;
    io_object_t               service;
    CFDataRef                 macAddress = nil;
	
    kernResult = IOMasterPort(MACH_PORT_NULL, &master_port);
    if (kernResult != KERN_SUCCESS) {
        DDLogDebug(@"IOMasterPort returned %d\n", kernResult);
        return nil;
    }
	
    matchingDict = IOBSDNameMatching(master_port, 0, "en0");
    if(!matchingDict) {
        DDLogDebug(@"IOBSDNameMatching returned empty dictionary\n");
        return nil;
    }
	
    kernResult = IOServiceGetMatchingServices(master_port, matchingDict, &iterator);
    if (kernResult != KERN_SUCCESS) {
        DDLogDebug(@"IOServiceGetMatchingServices returned %d\n", kernResult);
        return nil;
    }
	
    while((service = IOIteratorNext(iterator)) != 0)
        {
        io_object_t        parentService;
		
        kernResult = IORegistryEntryGetParentEntry(service, kIOServicePlane, &parentService);
        if(kernResult == KERN_SUCCESS)
            {
            if(macAddress) CFRelease(macAddress);
			
            macAddress = IORegistryEntryCreateCFProperty(parentService, CFSTR("IOMACAddress"), kCFAllocatorDefault, 0);
            IOObjectRelease(parentService);
            }
        else {
            DDLogDebug(@"IORegistryEntryGetParentEntry returned %d\n", kernResult);
        }
		
        IOObjectRelease(service);
        }
	
    return CFBridgingRelease(macAddress);
}

#endif

@implementation NSLocale (FoundationAdditions)


+(NSString*) timeComponentSeparator
{
    static NSString* separator;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        // http://stackoverflow.com/questions/4109587/how-to-localize-a-timer-on-iphone
        
        NSDate *aDate = [NSDate dateWithTimeIntervalSinceReferenceDate:((24*60*60)+62)];
        
        // Get the localized time string
        NSDateFormatter *aFormatter = [[NSDateFormatter alloc] init];
        [aFormatter setDateStyle:NSDateFormatterNoStyle];
        [aFormatter setTimeStyle:NSDateFormatterShortStyle];
        NSString *aTimeString = [aFormatter stringFromDate:aDate]; // Not using +localizedStringFromDate... because it is iOS 4.0+
        
        // Get time component separator
        NSCharacterSet *aCharacterSet = [NSCharacterSet characterSetWithCharactersInString:@":-."];
        NSRange aRange = [aTimeString rangeOfCharacterFromSet:aCharacterSet];
        NSString *aTimeComponentSeparator = [aTimeString substringWithRange:aRange];
        
        
        // Failsafe
        if ([aTimeComponentSeparator length] != 1) {
            aTimeComponentSeparator = @":";
        }
        separator = [aTimeComponentSeparator copy];
    });
    return separator;
}

@end


NSString* BSTrackingURLString(NSString* baseString, NSString* term)
{
    NSDictionary* infoDictionary = [[NSBundle mainBundle] infoDictionary];
    NSString* appDisplayName = BSGetAppDisplayName();
    static NSCharacterSet* urlValueCharacterSet;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSMutableCharacterSet* charSet = [[NSCharacterSet URLQueryAllowedCharacterSet] mutableCopy];
        [charSet removeCharactersInString:@"="];
        urlValueCharacterSet = [charSet copy];
    });
    NSString* appNameEscaped=[appDisplayName stringByAddingPercentEncodingWithAllowedCharacters:urlValueCharacterSet];
    NSString* termEscaped = [term stringByAddingPercentEncodingWithAllowedCharacters:urlValueCharacterSet];
    NSString* appVersionEscaped = [infoDictionary[@"CFBundleShortVersionString"] stringByAddingPercentEncodingWithAllowedCharacters:urlValueCharacterSet];
    NSString* url = [NSString stringWithFormat:@"%@?utm_campaign=Application&utm_source=%@&utm_medium=Application&utm_content=%@-%@&utm_term=%@",baseString,appNameEscaped,appNameEscaped,appVersionEscaped,termEscaped];
    return url;
}

NSString* BSGetAppDisplayName(void)
{
    static NSString* displayName = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSDictionary* infoDictionary = [[NSBundle mainBundle] infoDictionary];
        displayName = [infoDictionary objectForKey:@"BSAppDisplayName"];
    });
    return displayName;
}


