//
//  BSSpeechTimerMemento.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-07-13.
//
//
#import "FoundationAdditions.h"
#import "BSSpeechTimerMemento.h"
#import "CoreDataAdditions.h"
#import "BSSpeechLog.h"
#import "BSSpeechType.h"

@interface BSSpeechTimerMemento ()


@end

@implementation BSSpeechTimerMemento {
    NSURL* _speechLogObjectURI;
    NSURL* _speechTypeObjectURI;
}

- (id)initWithCoder:(NSCoder *)decoder
{
    if (self = [super init]) {
        _speechLogObjectURI = [decoder decodeObjectOfClass:[NSURL class] forKey:@"speechLogObjectURI"];
        _speechTypeObjectURI = [decoder decodeObjectOfClass:[NSURL class]  forKey:@"speechTypeObjectURI"];
		self.timerStarted = [decoder decodeBoolForKey:@"timerStarted"];
		self.lastTimeMark = [decoder decodeIntForKey:@"lastTimeMark"];
        
        _greenButtonState = [decoder decodeIntForKey:@"greenButtonState"];
        _redButtonState = [decoder decodeIntForKey:@"redButtonState"];
        
        self.lastOratorName = [decoder  decodeObjectOfClass:[NSURL class] forKey:@"lastOratorName"];
        self.lastOratorEmailAddresses = [decoder decodeObjectOfClasses:[NSSet setWithObjects:[NSSet class],[NSString class], nil] forKey:@"lastOratorEmailAddresses"];

        NSSet* pendingNotificationRequestIdentifiers = [decoder decodeObjectOfClasses:[NSSet setWithObjects:[NSSet class], [NSString class], nil] forKey:@"pendingNotificationRequestIdentifiers"];
        [self.pendingNotificationRequestIdentifiers unionSet:pendingNotificationRequestIdentifiers];
    }
    return self;
}


- (void)encodeWithCoder:(NSCoder *)encoder
{
    NSMutableArray* managedObjects = [NSMutableArray new];
    if (_speechLog) {
        [managedObjects addObject:_speechLog];
    }
    if (_speechType) {
        [managedObjects addObject:_speechType];
    }
    NSError __autoreleasing* permanentIDError = nil;
    [self.delegate.managedObjectContext obtainPermanentIDsForObjects:managedObjects error:&permanentIDError];
    if (permanentIDError) {
        DDLogWarn(@"Error obtaining permanent ID: %@",permanentIDError);
    }
    
    if (_speechLog) {
        _speechLogObjectURI = [[_speechLog objectID] URIRepresentation];
    }
    if (_speechLogObjectURI) {
        [encoder encodeObject:_speechLogObjectURI forKey:@"speechLogObjectURI"];
    }
    if (_speechType) {
        _speechTypeObjectURI = [[_speechType objectID] URIRepresentation];
    }
    if (_speechTypeObjectURI) {
        [encoder encodeObject:_speechTypeObjectURI forKey:@"speechTypeObjectURI"];
    }
    
    if (_pendingNotificationRequestIdentifiers) {
        [encoder encodeObject:_pendingNotificationRequestIdentifiers forKey:@"pendingNotificationRequestIdentifiers"];
    }
    
	[encoder encodeBool:self.timerStarted forKey:@"timerStarted"];
	[encoder encodeInt:self.lastTimeMark forKey:@"lastTimeMark"];
    [encoder encodeInt:self.greenButtonState forKey:@"greenButtonState"];
    [encoder encodeInt:self.redButtonState forKey:@"redButtonState"];
    
    id emailAddresses = self.lastOratorEmailAddresses;
    if (emailAddresses) {
        [encoder encodeObject:emailAddresses forKey:@"lastOratorEmailAddresses"];
    }
    id oratorName = self.lastOratorName;
    if (oratorName) {
        [encoder encodeObject:oratorName forKey:@"lastOratorName"];
    }
}


#pragma mark Property Access

@synthesize speechLog = _speechLog;

-(BSSpeechLog *)speechLog
{
    if (!_speechLog && _speechLogObjectURI) {
        NSError* fetchError = nil;
        _speechLog = (BSSpeechLog*) [self.delegate.managedObjectContext managedObjectForURIRepresentation:_speechLogObjectURI error:&fetchError];
        if (fetchError) {
            DDLogWarn(@"Error fetching %@ error is %@",_speechLogObjectURI,fetchError);
        }
    }
    return _speechLog;
}

-(void)setSpeechLog:(BSSpeechLog *)speechLog
{
    if (_speechLog != speechLog) {
        _speechLog = speechLog;
        _speechLogObjectURI = nil;
    }
}
//

@synthesize speechType = _speechType;

-(BSSpeechType *)speechType
{
    if (!_speechType && _speechTypeObjectURI) {
        _speechType = (BSSpeechType*) [self.delegate.managedObjectContext managedObjectForURIRepresentation:_speechTypeObjectURI error:nil];
    }
    return _speechType;
}

+(BOOL)supportsSecureCoding
{
    return YES;
}


-(void)setSpeechType:(BSSpeechType *)speechType
{
    if (_speechType != speechType) {
        _speechType = speechType;
        _speechTypeObjectURI = nil;
    }
}


-(BSSpeechTimerControlButtonState)greenButtonState
{
    return _greenButtonState ==  BSSpeechTimerControlButtonStateNone ? BSSpeechTimerControlButtonStateStart : _greenButtonState;
}

-(BSSpeechTimerControlButtonState)redButtonState
{
    return _redButtonState  ==  BSSpeechTimerControlButtonStateNone ? BSSpeechTimerControlButtonStateStop : _redButtonState;
}

@synthesize pendingNotificationRequestIdentifiers = _pendingNotificationRequestIdentifiers;

-(NSMutableSet<NSString *> *)pendingNotificationRequestIdentifiers
{
    if (!_pendingNotificationRequestIdentifiers) {
        _pendingNotificationRequestIdentifiers = [NSMutableSet new];
    }
    return _pendingNotificationRequestIdentifiers;
}
@end
