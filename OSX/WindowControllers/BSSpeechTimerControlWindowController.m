//
//  BSSpeechTimerControlWindowController.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//
#import <QuartzCore/QuartzCore.h>
#import <AddressBook/AddressBook.h>

#import "FoundationAdditions.h"
#import "AppKitAdditions.h"

#import "BSSpeechTimerLogic.h"
#import "BSSpeechConfigLogic.h"
#import "BSLookupTextField.h"
#import "BSSpeechType.h"

#import "BSUserInterfaceDefaults.h"
#import "BSDisplayTextField.h"
#import "BSSpeechTimerLogic.h"
#import "BSTimeIntervalView.h"
#import "BSSpeechTimerControlWindowController.h"
#import "BSSpeechTimerWindowControllerOSX_Private.h"
#import "BSTimeIntervalFormatter.h"

@interface BSSpeechTimerControlWindowController ()<NSWindowDelegate,NSControlTextEditingDelegate,NSTextFieldDelegate,NSComboBoxDelegate,NSComboBoxDataSource>


@property (nonatomic,readonly,strong) NSTextField* oratorNameLabel;
@property (nonatomic,readonly,strong) NSTextField* oratorNameTextField;

@property (nonatomic,readonly,strong) NSComboBox* oratorNameComboBox;

@property (nonatomic,readonly,strong) NSTextField* speechTypeLabel;

// TODO: reinstate the pop-up button
@property (nonatomic,readonly,strong) NSPopUpButton* speechTypePopUpButton;

// TODO: remove speech type combo box.
@property (nonatomic,readonly,strong) NSComboBox* speechTypeComboBox;


@property (nonatomic,readonly,strong) NSTextField* timerBlinkTimeLabel;
@property (nonatomic,readonly,strong) NSProgressIndicator* timerProgressIndicator;
@property (nonatomic,readonly,strong) NSButton* startButton;
@property (nonatomic,readonly,strong) NSButton* stopButton;
@property (nonatomic,readonly,strong) NSButton* flagButton;

@property (nonatomic,strong) BSSpeechType* selectedSpeechType;

//@property (nonatomic) BOOL oratorNameDoingCompletion;
@property (nonatomic,strong) NSArray* oratorNamesCompletion;
@property (nonatomic,strong) NSMutableDictionary* oratorNamesCompletionToAddressBookID;

@property (nonatomic,copy) NSString* selectedOratorName;
@property (nonatomic,copy) NSString* previousOratorText;
@property (nonatomic,copy) NSString* selectedOratorRecordID;
@property (nonatomic) BOOL oratorNameLookupInProgress;

// this may point to NSTextView which doesn't support weak references
@property (nonatomic,strong) NSControl* oratorNameFieldEditor;

@end


@implementation BSSpeechTimerControlWindowController


+(NSCharacterSet*) nameSeparatorCharacterSet
{
    static NSCharacterSet* charSet;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSCharacterSet* whitespace = [NSCharacterSet whitespaceAndNewlineCharacterSet];
        NSCharacterSet* punctuation = [NSCharacterSet punctuationCharacterSet];
        NSMutableCharacterSet* cs = [NSMutableCharacterSet new];
        [cs formUnionWithCharacterSet:whitespace];
        [cs formUnionWithCharacterSet:punctuation];
        charSet = [cs copy];
    });
    return charSet;
}


-(void) loadSpeechTypesSelection
{
    BSDebugLog(@"load speech types");
    NSManagedObjectContext* objectContext = [self managedObjectContext];
    if (!objectContext) {
        BSDebugLog(@"Nil object context");
        return;
    }
    NSPopUpButton* speechTypePopupButton = self.speechTypePopUpButton;
    NSMenu* speechTypeMenu = speechTypePopupButton.menu;
    [speechTypeMenu removeAllItems];
    NSMenuItem* selectedItem = nil;
    BSSpeechType* selectedSpeechType = self.selectedSpeechType;
    NSArray* lst = [BSSpeechType listInManagedObjectContext:objectContext];
    NSDictionary* menuBindingOptions = @{
        NSAllowsNullArgumentBindingOption: @YES
    };
    for (BSSpeechType* speechType in lst) {
        NSMenuItem* menuItem = [[NSMenuItem alloc] initWithTitle:@"" action:@selector(selectSpeechType:) keyEquivalent:@""];
        //NSMenuItem* menuItem = [[NSMenuItem alloc] initWithTitle:BSNotNilString(speechType.speechTypeName) action:@selector(selectSpeechType:) keyEquivalent:@""];

        menuItem.target = self;
        menuItem.representedObject = speechType;
        [menuItem bind:@"title" toObject:speechType withKeyPath:@"speechTypeName" options:menuBindingOptions];
        [speechTypeMenu addItem:menuItem];
        if (speechType == selectedSpeechType) {
            selectedItem = menuItem;
        }
    }
    if (selectedItem) {
        [speechTypePopupButton selectItem:selectedItem];
    }
}

/*
 http://stackoverflow.com/questions/18674992/nstextfield-with-auto-suggestions-like-safaris-address-bar
 NSTextField solution candidates:
  * Only provide whole-word completion that is filtered from the suggestions text box
     - Filter the orator name suggestions to only partial names.
     - Create an NSTextField subclass that shows a popup window with an NSTableView showing the suggestions.
 
 Safari-like search field control
 http://bluerope.org/?p=74
 */

-(void) updateLookup
{
    if (self.oratorNameLookupInProgress) {
        return;
    }
    self.oratorNameLookupInProgress = YES;
    NSString* searchString = [self.oratorNameComboBox.stringValue copy];
    [[NSOperationQueue defaultInstance] addOperationWithBlock:^{
        ABSearchElement* (^searchElementForToken)() = ^(NSString* token){
            ABSearchElement* firstNameLookup = [ABPerson searchElementForProperty:kABFirstNameProperty label:nil key:nil value:token comparison:kABPrefixMatchCaseInsensitive];
            ABSearchElement* lastNameLookup = [ABPerson searchElementForProperty:kABLastNameProperty label:nil key:nil value:token comparison:kABPrefixMatchCaseInsensitive];
            ABSearchElement* nickNameLookup = [ABPerson searchElementForProperty:kABNicknameProperty label:nil key:nil value:token comparison:kABPrefixMatchCaseInsensitive];

            ABSearchElement* firstNamePhoneticLookup = [ABPerson searchElementForProperty:kABFirstNamePhoneticProperty label:nil key:nil value:token comparison:kABPrefixMatchCaseInsensitive];
            ABSearchElement* lastNamePhoneticLookup = [ABPerson searchElementForProperty:kABLastNamePhoneticProperty label:nil key:nil value:token comparison:kABPrefixMatchCaseInsensitive];
            
            ABSearchElement* elem = [ABSearchElement searchElementForConjunction:kABSearchOr children:@[firstNameLookup,lastNameLookup,nickNameLookup,firstNamePhoneticLookup,lastNamePhoneticLookup]];
            return elem;
        };
        ABSearchElement* search;
        NSArray* tokens = [searchString componentsSeparatedByCharactersInSet:[[self class] nameSeparatorCharacterSet]];
        if(tokens.count > 1) {
            NSMutableArray* childSearchElements = [NSMutableArray arrayWithCapacity:tokens.count];
            for(NSString* token in tokens) {
                if (token.length == 0) {
                    continue;
                }
                [childSearchElements addObject:searchElementForToken(token)];
            }
            search = [ABSearchElement searchElementForConjunction:kABSearchAnd children:childSearchElements];
        }  else {
            search = searchElementForToken(searchString);
        }
        
        ABAddressBook* addressBook = [ABAddressBook addressBook];
        NSArray* records = [addressBook recordsMatchingSearchElement:search];
        NSUInteger recordsCount = records.count;
        if (recordsCount > 0) {
            NSMutableArray* names = [NSMutableArray arrayWithCapacity:recordsCount];
            NSMutableDictionary* namesMapping = [NSMutableDictionary dictionaryWithCapacity:recordsCount];
            for (ABPerson* person in records) {
                if (![person isKindOfClass:[ABPerson class]]) {
                    continue;
                }
                UInt32 flags = (UInt32) [[person valueForProperty:kABPersonFlags] integerValue];
                if (flags & kABShowAsMask) {
                    // not really a person
                    continue;
                }
                NSMutableString* personName = [NSMutableString new];
                NSString* name1 = [person valueForProperty:kABFirstNameProperty];
                NSString* name2 = [person valueForProperty:kABLastNameProperty];
                if (flags & kABLastNameFirst) {
                    // swap names
                    id tmp = name2;
                    name2 = name1;
                    name1 = tmp;
                }
                if (name1.length > 0) {
                    [personName appendString:name1];
                }
                if (name2.length > 0) {
                    if (personName.length > 0) {
                        [personName appendString:@" "];
                    }
                    [personName appendString:name2];
                }
                NSString* recordID = person.uniqueId;
                if (recordID.length > 0) {
                    // make into one object
                    NSString* name = [personName copy];
                    [names addObject:name];
                    namesMapping[name] = recordID;
                }
            }
            //[names sortUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
            [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                self.oratorNameLookupInProgress = NO;
                if (names.count > 0) {
                    self.oratorNamesCompletion = names;
                    [self.oratorNamesCompletionToAddressBookID addEntriesFromDictionary:namesMapping];
                    [self.oratorNameFieldEditor complete:nil];
                    //[self.oratorNameTextField complete:nil];
                    NSComboBox* oratorNameComboBox = self.oratorNameComboBox;
                    [oratorNameComboBox reloadData];
                }
            }];
        } else {
            [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                self.oratorNameLookupInProgress = NO;
            }];
        }
    }];
}


-(void) updateOratorSuggestions:(NSTimer*) timer
{
    NSTextField* oratorNameTextField = self.oratorNameComboBox;
    NSString* newText = oratorNameTextField.stringValue;
    if (![self.previousOratorText isEqualToString:newText]) {
        self.selectedOratorRecordID = nil;
        self.selectedOratorName = nil;
        if (newText.length >= 2) {
            [self updateLookup];
        }
        self.previousOratorText = newText;
        [self updateOratorName];
    }
    
    if (!self.oratorNameFieldEditor) {
        // no longer editing
        [timer invalidate];
    }
}


-(void) updateOratorName
{
    NSString* oratorName = self.oratorNameTextField.stringValue;
    if (oratorName) {
        [self.speechTimerLogic setOratorName:oratorName addressBookRecordID:self.oratorNamesCompletionToAddressBookID[oratorName]];
    }
}


-(void) button:(NSButton*) button setSpeechTimerControlState:(BSSpeechTimerControlButtonState) state
{
    // TODO: set the button images/glyph icons.
    switch (state) {
        case BSSpeechTimerControlButtonStateStart:
            [button setTitle:NSLocalizedString(@"Start",@"Button Label")];
            break;
        case BSSpeechTimerControlButtonStateStop:
            [button setTitle:NSLocalizedString(@"Stop",@"Button Label")];
            break;
        case BSSpeechTimerControlButtonStatePause:
            [button setTitle:NSLocalizedString(@"Pause",@"Button Label")];
            break;
        case BSSpeechTimerControlButtonStateResume:
            [button setTitle:NSLocalizedString(@"Resume",@"Button Label")];
            break;
        case BSSpeechTimerControlButtonStateReset:
            [button setTitle:NSLocalizedString(@"Reset",@"Button Label")];
            break;
        default:
            [button setTitle:@""];
            break;
    }
}


-(BOOL) ensureSelectedSpeechType
{
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    if (!timerLogic.speechType) {
        BSSpeechType* selected = BSDiveRepresentedObject(self.speechTypePopUpButton.selectedItem, [BSSpeechType class]);
        if (selected) {
            timerLogic.speechType = selected;
            return YES;
        }
    }
    return NO;

}

#pragma mark Factory Methods

-(NSComboBox*) newComboBox
{
    NSComboBox* box = [[NSComboBox alloc] initWithFrame:NSZeroRect];
    return box;
}

-(NSButton*) newActionButton
{
    NSButton* btn = [[NSButton alloc] initWithFrame:NSZeroRect];
    //btn.buttonType = NSMomentaryChangeButton;
    btn.bezelStyle = NSTexturedRoundedBezelStyle;
    return btn;
}

#pragma mark Notification Handlers

-(void) updateTimerLightsText:(NSNotification*) notification
{
    [super updateTimerLightsText:notification];
    //self.timerBlinkTimeLabel.stringValue = BSNotNilString(self.speechTimerLogic.speechType.timeMarkBlinkLabel);
    self.timerProgressIndicator.indeterminate = NO;
}

-(void) updateButtonTexts:(NSNotification*) notification
{
    // superclass implenetation is empty.
    //BSSpeechTimerLogicUpdateButtonTextsNotification
    BSSpeechTimerLogic* logic = self.speechTimerLogic;
    [self button:self.startButton setSpeechTimerControlState:logic.greenButtonState];
    [self button:self.stopButton setSpeechTimerControlState:logic.redButtonState];
}

-(void) updateTimerDisplay:(NSNotification*) notification
{
    [super updateTimerDisplay:notification];
    // TODO: update progress view.
    self.timerProgressIndicator.doubleValue = self.speechTimerLogic.currentProgress;
}


-(void) reloadSpeechTypes:(NSNotification*) notification
{
    NSManagedObjectContext* managedObjectContext = self.speechTimerLogic.managedObjectContext;
    if ([notification.object managedObjectContext] != managedObjectContext) {
        return;
    }
    // TODO: reload speech types combo box
}

#pragma mark NSWindowController

- (id)initWithWindow:(NSWindow *)window
{
    self = [super initWithWindow:window];
    if (self) {
        // Initialization code here.
        window.title = NSLocalizedString(@"Timer Controls",@"Window Title");
        
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        NSDictionary* layoutMetrics = [params layoutMetrics];
        
        NSView* view = window.contentView;

        NSView* currentTimeView = self.currentTimeView;
        BSTimeIntervalView* timerIndicatorGreenLabel = self.timerIndicatorGreenLabel;
        BSTimeIntervalView* timerIndicatorYellowLabel = self.timerIndicatorYellowLabel;
        BSTimeIntervalView* timerIndicatorRedLabel = self.timerIndicatorRedLabel;
        NSProgressIndicator* timerProgressIndicator = self.timerProgressIndicator;
        NSTextField* oratorNameLabel = self.oratorNameLabel;
        //NSTextField* oratorNameTextField = self.oratorNameTextField;
        NSComboBox* oratorNameComboBox = self.oratorNameComboBox;

        NSTextField* speechTypeLabel = self.speechTypeLabel;
        //NSPopUpButton* speechTypePopUpButton = self.speechTypePopUpButton;
        NSComboBox* speechTypeComboBox = self.speechTypeComboBox;
        NSTextField* timerBlinkTimeLabel = self.timerBlinkTimeLabel;
        
        NSButton* startButton = self.startButton;
        NSButton* stopButton = self.stopButton;
        NSButton* flagButton = self.flagButton;
        
        [oratorNameComboBox setFocusRingType:NSFocusRingTypeExterior];

        [view addSubview:timerIndicatorGreenLabel];
        [view addSubview:timerIndicatorYellowLabel];
        [view addSubview:timerIndicatorRedLabel];

        [view addSubview:currentTimeView];
        [view addSubview:timerProgressIndicator];
        [view addSubview:timerBlinkTimeLabel];
        
        [view addSubview:oratorNameLabel];
        [view addSubview:oratorNameComboBox];
        
        [view addSubview:speechTypeLabel];
        //[view addSubview:speechTypePopUpButton];
        [view addSubview:speechTypeComboBox];
        
        [view addSubview:startButton];
        [view addSubview:stopButton];
        [view addSubview:flagButton];
        
        // TODO: check why keyboard navigation doesn't work with this even when next key view outlets are set.
        // maybe because it's a panel window and panels doesn't usually becomes key.
        /*
        oratorNameComboBox.nextKeyView = speechTypePopUpButton;
        speechTypePopUpButton.nextKeyView = startButton;
        startButton.nextKeyView = stopButton;
        stopButton.nextKeyView = flagButton;
         */
        
        
        NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,currentTimeView,timerIndicatorGreenLabel,timerIndicatorYellowLabel,timerIndicatorRedLabel,timerProgressIndicator,timerBlinkTimeLabel,speechTypeLabel,speechTypeComboBox,oratorNameLabel,oratorNameComboBox,startButton,stopButton,flagButton);
        [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, NSView* obj, BOOL *stop) {
            if (obj != view && [obj isKindOfClass:[NSView class]]) {
                obj.translatesAutoresizingMaskIntoConstraints = NO;
            }
        }];

        // horizontal layout
        
        // timer indicator widths
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[timerIndicatorGreenLabel]-[timerIndicatorYellowLabel]-[timerIndicatorRedLabel]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];

        [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];

        [view addConstraint:[NSLayoutConstraint constraintWithItem:flagButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationLessThanOrEqual toItem:startButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];

        // time view
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[currentTimeView]|" options:0 metrics:layoutMetrics views:viewBindings]];
        
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[timerProgressIndicator]-[timerBlinkTimeLabel]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];
        
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[oratorNameLabel]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[oratorNameComboBox]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[speechTypeLabel]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-defaultHorizontalMarginMetric-[speechTypeComboBox]-defaultHorizontalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];

        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|-[startButton]-[stopButton]-defaultHorizontalSeparatorMetric-[flagButton]-|" options:0 metrics:layoutMetrics views:viewBindings]];

        // vertical layout
        
        // timer indicator tops
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];

        // timer indicator heights
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];

        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationLessThanOrEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];

        
        [view addConstraint:[NSLayoutConstraint constraintWithItem:currentTimeView attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1.62f constant:0]];

        // progress bar
        [view addConstraint:[NSLayoutConstraint constraintWithItem:timerBlinkTimeLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerProgressIndicator attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:oratorNameComboBox attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:20]];
        
        // button rows at bottom
        [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
        [view addConstraint:[NSLayoutConstraint constraintWithItem:flagButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];

        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-defaultVerticalMarginMetric-[timerIndicatorGreenLabel]-0-[currentTimeView]-0-[timerProgressIndicator]-[oratorNameLabel]-[oratorNameComboBox]-[speechTypeLabel]-0-[speechTypeComboBox]-[startButton]-defaultVerticalMarginMetric-|" options:0 metrics:layoutMetrics views:viewBindings]];
        
        // ---
        
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:self selector:@selector(reloadSpeechTypes:) name:BSSpeechConfigLogicReloadSpeechTypesNotification object:nil];
    }
    return self;
}


+(instancetype) new
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    NSRect contentRect = [params[@"timerControlWindowContentRect"] rectValue];
    
    NSPanel* window = [[NSPanel alloc] initWithContentRect:contentRect styleMask:NSTitledWindowMask|NSUtilityWindowMask|NSClosableWindowMask|NSResizableWindowMask| NSMiniaturizableWindowMask backing:NSBackingStoreBuffered defer:YES];
    BSSpeechTimerControlWindowController* ctrl = [[self alloc] initWithWindow:window];
    window.delegate = ctrl;
    return ctrl;
}

#pragma mark NSWindowController

-(void)setDocument:(NSDocument *)document
{
    [super setDocument:document];
    if (document) {
        [self loadSpeechTypesSelection];
    }
}

#pragma mark Property Access


@synthesize oratorNameLabel = _oratorNameLabel;

-(NSTextField *)oratorNameLabel
{
    if (!_oratorNameLabel) {
        _oratorNameLabel = [self newDisplayLabel];
        _oratorNameLabel.stringValue = NSLocalizedString(@"Orator",@"Orator Name Label");
    }
    return _oratorNameLabel;
}

@synthesize oratorNameTextField = _oratorNameTextField;

-(NSTextField *)oratorNameTextField
{
    if (!_oratorNameTextField) {
        _oratorNameTextField = [[NSTextField alloc] initWithFrame:NSZeroRect];
        _oratorNameTextField.delegate = self;
    }
    return _oratorNameTextField;
}

@synthesize oratorNameComboBox = _oratorNameComboBox;

-(NSComboBox *)oratorNameComboBox
{
    if (!_oratorNameComboBox) {
        _oratorNameComboBox = [[NSComboBox alloc] initWithFrame:NSZeroRect];
        // initialize usesDataSource _first_ before setting dataSource.
        _oratorNameComboBox.usesDataSource = YES;
        _oratorNameComboBox.delegate = self;
        _oratorNameComboBox.dataSource = self;
    }
    return _oratorNameComboBox;
}


@synthesize speechTypeLabel = _speechTypeLabel;

-(NSTextField *)speechTypeLabel
{
    if (!_speechTypeLabel) {
        _speechTypeLabel = [self newDisplayLabel];
        _speechTypeLabel.stringValue = NSLocalizedString(@"Speech Type", @"Speech Type Label");
    }
    return _speechTypeLabel;
}

// TODO: remove the popup button

@synthesize speechTypePopUpButton = _speechTypePopUpButton;

-(NSPopUpButton *)speechTypePopUpButton
{
    if (!_speechTypePopUpButton) {
        _speechTypePopUpButton = [[NSPopUpButton alloc] initWithFrame:NSZeroRect pullsDown:NO];
        
    }
    return _speechTypePopUpButton;
}


@synthesize speechTypeComboBox = _speechTypeComboBox;

-(NSComboBox *)speechTypeComboBox
{
    if (!_speechTypeComboBox) {
        _speechTypeComboBox = [[NSComboBox alloc] initWithFrame:NSZeroRect];
        
    }
    return _speechTypeComboBox;
}


@synthesize timerBlinkTimeLabel = _timerBlinkTimeLabel;

-(NSTextField *)timerBlinkTimeLabel
{
    if (!_timerBlinkTimeLabel) {
        _timerBlinkTimeLabel = [self newDisplayLabel];
        _timerBlinkTimeLabel.stringValue = @"";
        [_timerBlinkTimeLabel bind:@"value" toObject:self withKeyPath:@"speechTimerLogic.speechType.timeMarkBlink" options:[[self class]labelBindingOptions]];
        [_timerBlinkTimeLabel.cell setFormatter:[BSTimeIntervalFormatter new]];
    }
    return _timerBlinkTimeLabel;
}

@synthesize timerProgressIndicator = _timerProgressIndicator;

-(NSProgressIndicator *)timerProgressIndicator
{
    if (!_timerProgressIndicator) {
        _timerProgressIndicator = [[NSProgressIndicator alloc] initWithFrame:NSZeroRect];
        _timerProgressIndicator.style = NSProgressIndicatorBarStyle;
        _timerProgressIndicator.displayedWhenStopped = YES;
        _timerProgressIndicator.usesThreadedAnimation = NO;
        _timerProgressIndicator.minValue = 0;
        _timerProgressIndicator.maxValue = 1;
    }
    return _timerProgressIndicator;
}

@synthesize startButton = _startButton;

-(NSButton *)startButton
{
    if (!_startButton) {
    
        _startButton = [self newActionButton];
        _startButton.target = self;
        _startButton.action = @selector(greenButtonPressed:);
        
        // coloring the button using CIMonochromeFilter doesn't work well with gray buttons – only shows tint color when clicked
        _startButton.title = NSLocalizedString(@"Start", @"Start Button");
    }
    return _startButton;
}

@synthesize stopButton = _stopButton;


-(NSButton *)stopButton
{
    if (!_stopButton) {
        _stopButton = [self newActionButton];
        _stopButton.title = NSLocalizedString(@"Stop", @"Stop Button");
        _stopButton.target = self;
        _stopButton.action = @selector(redButtonPressed:);
    }
    return _stopButton;
}


@synthesize flagButton = _flagButton;

-(NSButton *)flagButton
{
    if (!_flagButton) {
        _flagButton = [self newActionButton];
        _flagButton.title = NSLocalizedString(@"Flag", @"Flag button");
        _flagButton.target = self;
        _flagButton.action = @selector(flagButtonPressed:);
    }
    return _flagButton;
}



-(NSMutableDictionary *)oratorNamesCompletionToAddressBookID
{
    if (!_oratorNamesCompletionToAddressBookID) {
        _oratorNamesCompletionToAddressBookID = [NSMutableDictionary new];
    }
    return _oratorNamesCompletionToAddressBookID;
}

#pragma mark NSControl Delegate

- (void)controlTextDidBeginEditing:(NSNotification *)aNotification
{
    id sender = aNotification.object;
    if (sender == self.oratorNameComboBox) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        NSTimer* updateTimer = [NSTimer scheduledTimerWithTimeInterval:[params[@"oratorNameCompletionDelayInterval"] doubleValue] target:self selector:@selector(updateOratorSuggestions:) userInfo:nil repeats:YES];
        if ([updateTimer respondsToSelector:@selector(setTolerance:)]) {
            [updateTimer setTolerance:[params[@"oratorNameCompletionDelayToleranceInterval"] doubleValue]];
        }
        self.oratorNameFieldEditor = aNotification.userInfo[@"NSFieldEditor"];
    }
}

- (void)controlTextDidChange:(NSNotification *)aNotification
{
    BSDebugLog(@"%@",aNotification);
}


- (void)controlTextDidEndEditing:(NSNotification *)aNotification
{
    id sender = aNotification.object;
    if (sender == self.oratorNameComboBox) {
        self.selectedOratorName = self.oratorNameComboBox.stringValue;
        self.oratorNameFieldEditor = nil;
        [self updateOratorName];
    }
}

#pragma mark NSControlTextEditingDelegate

- (NSArray *)control:(NSControl *)control textView:(NSTextView *)textView completions:(NSArray *)words forPartialWordRange:(NSRange)charRange indexOfSelectedItem:(NSInteger *)index
{
    if (control == self.oratorNameTextField) {
        BSDebugLog(@"words: %@",words);
        if (index) {
            *index = -1;
        }
        return self.oratorNamesCompletion;
    }
    return nil;
}

#pragma mark NSWindowDelegate


#pragma mark NSComboBoxDataSource

- (NSInteger)numberOfItemsInComboBox:(NSComboBox *)aComboBox
{
    if (aComboBox == self.oratorNameComboBox) {
        return self.oratorNamesCompletion.count;
    }
    return 0;
}

- (id)comboBox:(NSComboBox *)aComboBox objectValueForItemAtIndex:(NSInteger)index
{
    if (aComboBox == self.oratorNameComboBox) {
        if (index >= 0) {
            return self.oratorNamesCompletion[index];
        }
    }
    return @NO;
}

#pragma mark NSComboBoxDelegate

- (void)comboBoxSelectionDidChange:(NSNotification *)notification
{
    NSComboBox* aComboBox = notification.object;
    if (aComboBox == self.oratorNameComboBox) {
        // TODO
    }
}

- (void)comboBoxWillPopUp:(NSNotification *)notification
{
    NSComboBox* aComboBox = notification.object;
    if (aComboBox == self.oratorNameComboBox) {
        // TODO
        //[aComboBox reloadData];
    }    
}

#pragma mark Action Handlers

-(void) greenButtonPressed:(id) sender
{
    BSDebugLog(@"Green button: %@",sender);
    [self ensureSelectedSpeechType];
    if (![self.speechTimerLogic greenButtonPressed:sender]) {
        BSDebugLog(@"Speech Type Unselected");
    }
}


-(void) redButtonPressed:(id) sender
{
    BSDebugLog(@"Red Button: %@",sender);
    [self ensureSelectedSpeechType];
    if (![self.speechTimerLogic redButtonPressed:sender]) {
        BSDebugLog(@"Speech Type Unselected");
    }
}


-(void) selectSpeechType:(id) sender
{
    BSSpeechType* selected = BSDiveRepresentedObject(sender, [BSSpeechType class]);
    //BSDebugLog(@"%@ %@ %@",NSStringFromSelector(_cmd),sender,selected);
    if (selected) {
        self.speechTimerLogic.speechType = selected;
    }
    
}


-(void) flagButtonPressed:(id) sender
{
    BSDebugLog(@"Flag button: %@",sender);
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc postNotificationName:BSSpeechTimerShowFlagNotification object:self.speechTimerLogic];
}


@end
