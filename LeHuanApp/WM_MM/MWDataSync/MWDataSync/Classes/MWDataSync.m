//
//  MWDataSync.m
//  MWDataSync
//
//  Created by apple on 2022/2/9.
//

#import "MWDataSync.h"
#import <objc/runtime.h>

static const char *MWDataSyncKey  = "MWDataSyncKey";
static const char *MWDataSyncEventKey  = "MWDataSyncEventKey";

@interface MWDataSyncProxy : NSObject
/** MWDataSync */
@property (nonatomic, weak) MWDataSync            *dataSync;
@end

@implementation MWDataSyncProxy
+ (BOOL)resolveInstanceMethod:(SEL)sel {
    class_addMethod(MWDataSyncProxy.class, sel, method_getImplementation(class_getInstanceMethod(MWDataSyncProxy.class, @selector(MWDataSyncProxyMethod))), method_getTypeEncoding(class_getInstanceMethod(MWDataSync.class, @selector(init))));
    return YES;
}
- (MWDataSync *)MWDataSyncProxyMethod {return self.dataSync;}
@end

@interface MWDataSync ()

/** 保存属性 */
@property (nonatomic, strong) NSMutableArray   *properties;

/** 保存setter方法 */
@property (nonatomic, strong) NSMutableArray   *setterNames;

/** 类型 */
@property (nonatomic, assign) MWDataSyncOption option;

/** 回调 */
@property (nonatomic, copy) MWDataSyncBlock    block;

/** 保存同步的数据 */
@property (nonatomic, weak) id                 syncObj;

/** MWDataSyncProxy */
@property (nonatomic, strong) MWDataSyncProxy  *proxy;

@end


@implementation MWDataSync


#pragma mark - 消息转发
- (id)forwardingTargetForSelector:(SEL)aSelector {
    [self addProperty:NSStringFromSelector(aSelector)];
    return self.proxy;
}


#pragma mark - 代理
static Class <MWDataSyncDelegate> _delegate;
+ (void)setDelegate:(Class<MWDataSyncDelegate>)delegate {
    _delegate = delegate;
}

+ (Class<MWDataSyncDelegate>)delegate {
    return _delegate;
}


#pragma mark - 构造方法
- (instancetype)initWithOption:(MWDataSyncOption)option {
    MWDataSync *data = MWDataSync.new;
    data.option = option;
    return data;
}
- (instancetype)addProperty:(NSString *)property {
    if (![self.properties containsObject:property]) {
        [self.properties addObject:property];
    }
    return self;
}

#pragma mark - Getter
- (MWDataSyncProxy *)proxy {
    if (!_proxy) {
        _proxy = MWDataSyncProxy.new;
        _proxy.dataSync = self;
    }
    return _proxy;
}

- (NSMutableArray *)properties {
    if (!_properties) {
        _properties = NSMutableArray.array;
    }
    return _properties;
}

- (NSMutableArray *)setterNames {
    if (!_setterNames && self.syncObj) {
        _setterNames = NSMutableArray.array;
        switch (self.option) {
            case MWDataSyncOption_Whitelist: {
                for (int i = 0; i < self.properties.count; i++) {
                    NSString *property_name = self.properties[i];
                    NSString *setterName = [NSString stringWithFormat:@"mwds_update_%@_%@_obj1:obj2:", NSStringFromClass([self.syncObj class]), property_name];
                    if (![self respondsToSelector:NSSelectorFromString(setterName)]) {
                        NSLog(@"【MWDataSync】- SyncError，未实现属性方法:%@", property_name);
                        continue;
                    }
                    [_setterNames addObject:setterName];
                }
            }
                break;

            default: {
                unsigned int ivar_num;
                objc_property_t *property_list = class_copyPropertyList([self.syncObj class], &ivar_num);
                for (int i = 0; i < ivar_num; i++) {
                    NSString *property_name = [NSString stringWithUTF8String:property_getName(property_list[i])];
                    NSString *setterName = [NSString stringWithFormat:@"mwds_update_%@_%@_obj1:obj2:", NSStringFromClass([self.syncObj class]), property_name];
                    if ([self respondsToSelector:NSSelectorFromString(setterName)]) [_setterNames addObject:setterName];
                }
                free(property_list);
            }
                break;
        }
    }
    return _setterNames;
}


#pragma mark - 同步数据
- (void)syncObject:(id)obj {
    [MWDataSync.delegate willSyncObj:obj properties:self.properties option:self.option];
    self.syncObj = obj;
    NSString *uid = [MWDataSync.delegate registerUniqueIdForObject:obj];
    NSArray *events = [MWDataSync.delegate registerEventsForObject:obj];
    for (NSString *event in events) {
        if (uid.length) {
            [NSNotificationCenter.defaultCenter postNotificationName:[NSString stringWithFormat:@"MWDSNotification_%@_%@", event, uid] object:self];
        }
        [NSNotificationCenter.defaultCenter postNotificationName:[NSString stringWithFormat:@"MWDSNotification_%@_", event] object:self];
    }
}


#pragma mark - 监听同步事件
/// 添加要同步的数据对象
+ (void)addSyncObject:(id)object {
    if (!object) {
        NSLog(@"【MWDataSync】- addSyncObjectError，object = %@", object);
        return;
    }
    MWDataSync *data = MWDataSync.new;
    data.syncObj = object;
    objc_setAssociatedObject(object, MWDataSyncKey, data, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    NSArray *events = [MWDataSync.delegate registerEventsForObject:object];
    NSString *uid = [MWDataSync.delegate registerUniqueIdForObject:object];
    for (NSString *event in events) {
        [NSNotificationCenter.defaultCenter addObserver:data selector:@selector(didReceivedSyncNotification:) name:[NSString stringWithFormat:@"MWDSNotification_%@_%@", event, uid ?: @""] object:nil];
    }
}

/// 移除要同步的数据对象
+ (void)removeSyncObject:(id)object {
    MWDataSync *data = objc_getAssociatedObject(object, MWDataSyncKey);
    if (!data) return;
    data.syncObj = nil;
    [NSNotificationCenter.defaultCenter removeObserver:data];
    objc_setAssociatedObject(object, MWDataSyncKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

/// 添加监听同步事件
+ (void)addObserver:(id)observer event:(NSString *)event objectUid:(NSString *)objectUid syncBlock:(MWDataSyncBlock)syncBlock {
    if (!observer || !event.length || !syncBlock) {
        NSLog(@"【MWDataSync】- addObserverError，observer = %@, event = %@, syncBlock = %@", observer, event, syncBlock);
        return;
    }
    MWDataSync *data = MWDataSync.new;
    data.block = syncBlock;
    NSMutableDictionary *events = objc_getAssociatedObject(observer, MWDataSyncEventKey);
    if (!events) {
        events = NSMutableDictionary.dictionary;
        objc_setAssociatedObject(observer, MWDataSyncEventKey, events, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    NSString *key = [NSString stringWithFormat:@"MWDSNotification_%@_%@", event, objectUid ?: @""];
    [events setValue:data forKey:key];
    [NSNotificationCenter.defaultCenter addObserver:data selector:@selector(didReceivedSyncNotification:) name:key object:nil];
}

/// 添加监听同步事件
+ (void)addObserver:(id)observer object:(id)object syncBlock:(MWDataSyncBlock)syncBlock {
    NSArray *events = [MWDataSync.delegate registerEventsForObject:object];
    NSString *uid = [MWDataSync.delegate registerUniqueIdForObject:object];
    for (NSString *event in events) {
        [MWDataSync addObserver:observer event:event objectUid:uid syncBlock:syncBlock];
    }
}

/// 移除要监听的对象
+ (void)removeObserver:(id)observer event:(NSString *)event {
    NSMutableDictionary *events = objc_getAssociatedObject(observer, MWDataSyncEventKey);
    if (!events) return;

    if (event.length) {
        NSArray *allKeys = events.allKeys;
        for (NSString *key in allKeys) {
            if ([key containsString:[NSString stringWithFormat:@"MWDSNotification_%@_", event]]) {
                [NSNotificationCenter.defaultCenter removeObserver:events[key]];
                [events setValue:nil forKey:key];
            }
        }
    } else {
        for (NSString *key in events.allKeys) {
            [NSNotificationCenter.defaultCenter removeObserver:events[key]];
        }
        [events removeAllObjects];
    }
}

/// 移除要监听的对象
+ (void)removeObserver:(id)observer object:(id)object {
    NSArray *events = [MWDataSync.delegate registerEventsForObject:object];
    for (NSString *event in events) {
        [MWDataSync removeObserver:observer event:event];
    }
}


#pragma mark - 收到同步事件通知
- (void)didReceivedSyncNotification:(NSNotification *)notification {
    MWDataSync *data = notification.object;
    if (self == data) return;
    if (self.syncObj) {
        // 如果data有值，代表是SyncObject的回调，进行数据更新
        [self updateFromDataSync:data];
    } else {
        // 如果data为空，代表是Observer的回调，进行Block回调
        if (self.block) {
            self.block(data.syncObj, data.properties, data.option);
        }
    }
}

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
#pragma mark - 更新数据
- (void)updateFromDataSync:(MWDataSync *)dataSync {
    if (!dataSync.setterNames.count) return;
    id obj1 = self.syncObj;
    id obj2 = dataSync.syncObj;
    if (!obj1 || !obj2) return;
    for (NSString *setterName in dataSync.setterNames) {
        [self performSelector:NSSelectorFromString(setterName) withObject:obj1 withObject:obj2];
    }
}
#pragma clang diagnostic pop





@end
