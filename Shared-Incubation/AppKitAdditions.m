//
//  NSColor+AppKitAdditions.m
//  Scuttlebutt
//
//  Created by Sasmito Adibowo on 09-07-12.
//  Copyright (c) 2012 Basil Salad Software. All rights reserved.
//


#if !__has_feature(objc_arc)
#error Need automatic reference counting to compile this.
#endif

#import "FoundationAdditionsMacros.h"
#import "AppKitAdditions.h"
#import "NSError+BasilSaladCommons.h"


NSString* const BSAppStoreReceiptsFolderName = @"App Store Receipts";


void BSRectSnapWithin(NSRect *myFrame_p,NSRect constraintsFrame)
{
	// second make sure it's within the screen's visible coordinates.
	if (myFrame_p->origin.x <= constraintsFrame.origin.x) {
		myFrame_p->origin.x = constraintsFrame.origin.x + 1;
	}
	if (myFrame_p->origin.y <= constraintsFrame.origin.y) {
		myFrame_p->origin.y = constraintsFrame.origin.y + 1;
	}
	
	
	CGFloat offscreenX = myFrame_p->origin.x + myFrame_p->size.width
    - (constraintsFrame.origin.x + constraintsFrame.size.width);
	CGFloat offscreenY = myFrame_p->origin.y + myFrame_p->size.height
    - (constraintsFrame.origin.y + constraintsFrame.size.height);
	
	if (offscreenX > 0) {
		myFrame_p->origin.x -= offscreenX;
	}
	if (offscreenY > 0) {
		myFrame_p->origin.y -= offscreenY;
	}
    if (myFrame_p->size.width > constraintsFrame.size.width) {
        myFrame_p->size.width = constraintsFrame.size.width;
    }
    if (myFrame_p->size.height > constraintsFrame.size.height) {
        myFrame_p->size.height = constraintsFrame.size.height;
    }
}

@implementation NSColor (AppKitAdditions)

@end




id BSDiveRepresentedObject(id objectWrapper,Class soughtClass) {
	if (!objectWrapper) {
		return nil;
	} else if ([objectWrapper isKindOfClass:soughtClass]) {
		return objectWrapper;
	} else if ([objectWrapper respondsToSelector:@selector(representedObject)]) {
		id obj = [objectWrapper representedObject];
		return BSDiveRepresentedObject(obj,soughtClass);
	} else {
		return nil;
	}
}

NSMutableArray* BSDiveRepresentedObjectArray(NSArray* objectWrappers,Class soughtClass) {
	NSMutableArray* result = [NSMutableArray arrayWithCapacity:objectWrappers.count];
	for(id wrapper in objectWrappers) {
		id obj = BSDiveRepresentedObject(wrapper,soughtClass);
		if (obj) {
			[result addObject:obj];
		}
	}
	return result;
}


NSString* BSSetupApplicationSupportFolder(NSError* __autoreleasing* errorReturn) {
	NSBundle* const mainBundle = [NSBundle mainBundle];
	NSDictionary* const infoDictionary = [mainBundle infoDictionary];
	NSString* const appName = [infoDictionary objectForKey:@"CFBundleName"];
	if (!appName) {
		DDLogCError(@"No application bundle");
		return nil;
	}
	NSFileManager* const fileManager = [NSFileManager defaultManager];
	
	NSString* applicationSupportFolderName = nil;
	
	// Create the "~/Library/Application Support/News Anchor" folder if it's not there yet
	NSError* lastError = nil;
	NSString* supportFolder = nil;
	NSArray* paths = NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory,NSUserDomainMask,YES);
	for(NSString* path in paths) {
		supportFolder = [path stringByAppendingPathComponent:appName];
		BOOL isDirectory = NO;
		BOOL exists = [fileManager fileExistsAtPath:supportFolder isDirectory:&isDirectory];
		BOOL writeable = [fileManager isWritableFileAtPath:supportFolder];
		if (exists && isDirectory && writeable) {
			// already exists and is a directory.
			applicationSupportFolderName = supportFolder;
		} else {
			lastError = nil;
			if ([fileManager createDirectoryAtPath:supportFolder withIntermediateDirectories:YES attributes:nil error:&lastError]) {
				applicationSupportFolderName = supportFolder;
				break;
			}
			if (lastError) {
				DDLogCError(@"Error creating folder \"%@\" %@",supportFolder,lastError);
			}
		}
	}
	
	if (!applicationSupportFolderName) {
		DDLogCError(@"Could not find application support folder: %@",supportFolder);
		if (errorReturn) {
			NSMutableDictionary* userInfo = [NSMutableDictionary dictionaryWithCapacity:7];
			[userInfo setObject:[NSString localizedStringWithFormat:@"Could not find application support folder."] forKey:NSLocalizedDescriptionKey];
			if (supportFolder) {
				[userInfo setObject:[NSString localizedStringWithFormat:@"Please verify whether folder \"%@\" exists and you are able to write to that folder.",supportFolder]
							 forKey:NSLocalizedRecoverySuggestionErrorKey];
			} else {
				[userInfo setObject:[NSString localizedStringWithFormat:@"Please verify whether you have a home folder and the volume is not full."]
							 forKey:NSLocalizedRecoverySuggestionErrorKey];
			}
			if (lastError) {
				[userInfo setObject:lastError forKey:NSUnderlyingErrorKey];
			}
			
			*errorReturn = [NSError errorWithDomain:BSCommonsErrorDomain code:BSAppSupportFolderError userInfo:userInfo];
		}
		return nil;
	}
	return applicationSupportFolderName;
	
}


//

NSString* BSStringFromSaveOperationType(NSSaveOperationType saveOperationType)
{
    switch (saveOperationType) {
        case NSSaveOperation:
            return @"NSSaveOperation";
        case NSSaveAsOperation:
            return @"NSSaveAsOperation";
        case NSSaveToOperation:
            return @"NSSaveToOperation";
        case NSAutosaveElsewhereOperation:
            return @"NSAutosaveElsewhereOperation";
        case NSAutosaveAsOperation:
            return @"NSAutosaveAsOperation";
        default:
            return [NSString stringWithFormat:@"(unknown type: %d)",(int)saveOperationType];
    }
}


// ---

@implementation  NSViewController (AppKitAdditions)

-(void) showModalError:(NSError*) error
{
    NSAlert* alert = [NSAlert alertWithError:error];
    [alert beginSheetModalForWindow:self.view.window modalDelegate:self didEndSelector:@selector(errorModalAlertDidEnd:returnCode:contextInfo:) contextInfo:nil];
}


- (void) errorModalAlertDidEnd:(NSAlert *)alert returnCode:(NSInteger)returnCode contextInfo:(void *)contextInfo
{
    DDLogDebug(@"Error modal alert did end");
}


@end


@implementation NSView (AppKitAdditions)

-(void) recurseSubviewsWithBlock:(BOOL (^)(NSView* subview)) recurseBlock
{
    for (NSView* subview in self.subviews) {
        if (!recurseBlock(subview)) {
            return;
        }
        [subview recurseSubviewsWithBlock:recurseBlock];
    }
}

@end


//--

@implementation NSOutlineView (AppKitAdditions)

-(id) selectedItem
{
    NSInteger selectedRow = [self selectedRow];
    if (selectedRow >= 0) {
        return [self itemAtRow:selectedRow];
    }
    return nil;
}

@end


// ---

@implementation NSAlert (AppKitAdditions)


@end


@implementation NSWindow (AppKitAdditions)

- (BOOL)endEditing
{
	bool success;
	id responder = [self firstResponder];
	// If we're dealing with the field editor, the real first responder is
	// its delegate.
	if ( (responder != nil) && [responder isKindOfClass:[NSTextView class]] && [(NSTextView*)responder isFieldEditor] )
        responder = ( [[responder delegate] isKindOfClass:[NSResponder class]] ) ? [responder delegate] : nil;
    
	success = [self makeFirstResponder:nil];
	return success;
}


-(void) snapToMouseLocation
{
    NSScreen* screen = nil;
    NSEvent* currentEvent = [[NSApplication sharedApplication] currentEvent];
    if (currentEvent.type != NSPeriodic) {
        screen = currentEvent.window.screen;
    }
    if (!screen) {
        screen = [NSScreen mainScreen];
    }
    NSPoint mouseLocation = [NSEvent mouseLocation];
    NSRect visibleScreenFrame = [screen visibleFrame];
    NSRect windowFrame = self.frame;
    
    // nudge a bit so that it doesn't stick sourly to screen edge.
    const CGFloat vGap = 40;
    const CGFloat hGap = 40;

    visibleScreenFrame.origin.y += vGap;
    visibleScreenFrame.size.height -= vGap * 2;
    visibleScreenFrame.origin.x += hGap;
    visibleScreenFrame.size.width -= hGap * 2;
    
    // first position the window so that the mouse position is at its center.
    windowFrame.origin.x = roundf(mouseLocation.x - windowFrame.size.width / 2);
    windowFrame.origin.y = roundf(mouseLocation.y - windowFrame.size.height / 2);
    
    // then nudge to fit within the visible frame.
    BSRectSnapWithin(&windowFrame, visibleScreenFrame);
    
    [self setFrame:windowFrame display:NO];
    [self layoutIfNeeded];
}

@end


@implementation NSWindowController (AppKitAdditions)

-(NSManagedObjectContext*) managedObjectContext
{
    id doc = self.document;
    if ([doc respondsToSelector:@selector(managedObjectContext)]) {
        return [doc managedObjectContext];
    }
    return nil;
}

@end


@implementation NSScreen(FoundationAdditions)

+(NSScreen*) largestScreen
{
    NSScreen* presentationScreen = [NSScreen mainScreen];
    NSArray* screens = [self screens];
    if (screens.count > 1) {
        // find the largest screen in physical size.
        CGFloat largestArea = 0;
        for (NSScreen* screen in screens) {
            NSDictionary *description = [screen deviceDescription];
            CGSize displayPhysicalSize = CGDisplayScreenSize([[description objectForKey:@"NSScreenNumber"] unsignedIntValue]);
            CGFloat screenArea = displayPhysicalSize.width * displayPhysicalSize.height;
            if (screenArea > largestArea) {
                largestArea = screenArea;
                presentationScreen = screen;
            }
        }
    }
    return presentationScreen;
}

@end


