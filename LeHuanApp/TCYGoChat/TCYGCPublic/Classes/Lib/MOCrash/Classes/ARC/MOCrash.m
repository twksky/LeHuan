//
//  MOCrash.m
//  MOCrash
//
//  Created by MOiMac on 2021/7/26.
//

#import "MOCrash.h"
#import "MOCrashFunctions.h"
#import "MOCrashDebugView.h"
#import "MOCrashContainers.h"
#import "MOCrashError.h"
#import "MOCrashKVODelegate.h"
#import "MOCrashTimerExcTarget.h"


///声明一个全局的IMP链表
static IMPlist impList;
///声明一个全局的错误信息结构体
static MOErrorInfos errors;
///声明错误信息处理handler
MOCrashErrorHandler _Nullable _errorHandler;
///声明保存需要忽略的类前缀数组
static NSArray *_ignorePrefixes;
///是否显示debugView
static BOOL _showDebugView;
/** 动态添加方法的imp*/
static inline int MODynamicAddMethodIMP(id self,SEL _cmd,...){
#ifdef DEBUG
#else
#endif
    return 0;
}

/** 是否是系统类*/
static inline BOOL IsSystemClass(Class cls){
    BOOL isSystem = NO;
    NSString *className = NSStringFromClass(cls);
    if ([className hasPrefix:@"NS"]) {
        isSystem = YES;
        return isSystem;
    }
    NSBundle *mainBundle = [NSBundle bundleForClass:cls];
    if (mainBundle == [NSBundle mainBundle]) {
        isSystem = NO;
    }else{
        isSystem = YES;
    }
    return isSystem;
}

/** 是否是白名单类*/
static BOOL isInIgnorePrefixes(Class cls) {
    //遍历不能内联到IsSystemClass方法，否则存在内存泄露
    __block BOOL isIgnore = NO;
    if (_ignorePrefixes.count>0) {
        NSString *className = NSStringFromClass(cls);
        [_ignorePrefixes enumerateObjectsUsingBlock:^(NSString * prefix, NSUInteger idx, BOOL * _Nonnull stop) {
            if ([className hasPrefix:prefix]) {
                isIgnore = YES;
                *stop = YES;
            }
        }];
    }
    return isIgnore;
}

/** 错误发生在viewdidload中的时候获取发生错误的视图控制器的类名*/
//static inline NSString *GetClassNameOfViewControllerIfErrorHappensInViewDidloadProcessWithCallStackSymbols(NSArray *callStackSymbolsArr){
//    __block NSString *className;
//    if (callStackSymbolsArr != nil) {
//        for (int i = 3; i < callStackSymbolsArr.count; i++) {
//            NSString *symbol = callStackSymbolsArr[i];
//            if ([symbol containsString:@"UIKit"]) {
//                NSString *lastSymbol = callStackSymbolsArr[i-1];
//                if ([lastSymbol containsString:@"viewDidLoad"]) {
//                    if ([lastSymbol rangeOfString:@"-["].length>0) {
//                        NSRange beginRange = [lastSymbol rangeOfString:@"-["];
//                        NSRange endRange = [lastSymbol rangeOfString:@"viewDidLoad"];
//                        NSInteger length = endRange.location-1-(beginRange.location+beginRange.length);
//                        className = [lastSymbol substringWithRange:NSMakeRange(beginRange.location+beginRange.length, length)];
//                        break;
//                    }else{
//
//                    }
//                }
//            }
//        }
//    }
//    return className;
//}


#pragma mark -
#pragma mark - MOCrashHandler

@interface MOCrashHandler : NSObject
+ (nonnull instancetype)sharedMOCrashHandler;
- (void)forwardingCrashMethodInfos:(NSDictionary *_Nullable)infos;
@end

@implementation MOCrashHandler

static MOCrashHandler *_instance;

+ (id)allocWithZone:(struct _NSZone *)zone{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _instance = [super allocWithZone:zone];
    });
    return _instance;
}

+ (nonnull instancetype)sharedMOCrashHandler{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _instance = [[self alloc] init];
    });
    return _instance;
}

- (id)copyWithZone:(NSZone *)zone{
    return _instance;
}

- (void)forwardingCrashMethodInfos:(NSDictionary *_Nullable)infos{
#ifdef DEBUG
#else
#endif
}

@end


#pragma mark - NSObject + UNRecognizedSelHandler
@interface NSObject (UNRecognizedSelHandler)
@end

@implementation NSObject (UNRecognizedSelHandler)
static NSString *const MOCrashErrorClassName = @"MOCrashError_ClassName";
static NSString *const MOCrashErrorFunctionName = @"MOCrashError_FunctionName";
static NSString *const MOCrashErrorViewController = @"MOCrashError_ViewController";

//将崩溃信息转发到一个指定的类中执行FastForwarding
- (id)MOCrash_forwardingTargetForSelector:(SEL)selector{
    /*判断当前类有没有重写消息转发的相关方法*/
        if ([self isEqual:[NSNull null]] || ![self overideForwardingMethods]) {//没有重写消息转发方法
            NSArray *callStackSymbolsArr = [NSThread callStackSymbols];
//            NSString *vcClassName = GetClassNameOfViewControllerIfErrorHappensInViewDidloadProcessWithCallStackSymbols(callStackSymbolsArr);
            //判断是否是viewdidload方法出错
            errors = MOCrashErrorInfosMake([NSStringFromClass(self.class) cStringUsingEncoding:NSASCIIStringEncoding], [NSStringFromSelector(selector) cStringUsingEncoding:NSASCIIStringEncoding]);
            class_addMethod([MOCrashHandler class], selector, (IMP)MODynamicAddMethodIMP, "v@:");
            [[MOCrashHandler sharedMOCrashHandler]forwardingCrashMethodInfos:
             @{MOCrashErrorClassName:NSStringFromClass(self.class),
               MOCrashErrorFunctionName:NSStringFromSelector(selector),
//               MOCrashErrorViewController:[[MOCrashDegradeAssist Assist]topViewController]
             }];
            MOCrashError *crashError = [MOCrashError errorWithType:MOCrashErrorTypeUnrecognizedSelector
                                          infos:@{
                                              MOCrashErrorUnrecognizedSel_Reason:[NSString stringWithFormat:@"UNRecognized Selector:'%@' sent to instance %@",NSStringFromSelector(selector),self],
//                                              MOCrashErrorUnrecognizedSel_VC:vcClassName == nil?([[MOCrashDegradeAssist Assist]topViewController] == nil?@"":[[MOCrashDegradeAssist Assist]topViewController]):vcClassName,
                                              MOCrashErrorCallStackSymbols:callStackSymbolsArr
                                          }];
            if (_showDebugView) {
                [[MOCrashDebugView sharedDebugView]addErrorInfo:crashError.errorInfos];
            }
//            [[MOCrashDegradeAssist Assist]handleError:MOCrashError];
            if (_errorHandler) {
                _errorHandler(crashError);
            }
            return [MOCrashHandler sharedMOCrashHandler];
        }
    return [self MOCrash_forwardingTargetForSelector:selector];
}

- (BOOL)overideForwardingMethods{
    BOOL overide = NO;
    overide = (class_getMethodImplementation([NSObject class], @selector(forwardInvocation:)) != class_getMethodImplementation([self class], @selector(forwardInvocation:))) ||
    (class_getMethodImplementation([NSObject class], @selector(forwardingTargetForSelector:)) != class_getMethodImplementation([self class], @selector(forwardingTargetForSelector:)));
    return overide;
}

void dynamicMethodIMP(id self,SEL _cmd){
}


- (NSMethodSignature *)MOCrash_methodSignatureForSelector:(SEL)aSelector {
    if ([self isKindOfClass:NSClassFromString(@"SKInvocationQueueProxy")]) {
          return [self MOCrash_methodSignatureForSelector:aSelector];
    }
    if (![self respondsToSelector:aSelector]) {
        NSMethodSignature *methodSignature = [self MOCrash_methodSignatureForSelector:aSelector];
        if (class_addMethod([self class], aSelector, (IMP)dynamicMethodIMP, "v@:")) {//方法参数的获取存在问题
            NSArray *callStackSymbolsArr = [NSThread callStackSymbols];
//            NSString *vcClassName = GetClassNameOfViewControllerIfErrorHappensInViewDidloadProcessWithCallStackSymbols(callStackSymbolsArr);
            //判断是否是viewdidload方法出错
            errors = MOCrashErrorInfosMake([NSStringFromClass(self.class) cStringUsingEncoding:NSASCIIStringEncoding], [NSStringFromSelector(aSelector) cStringUsingEncoding:NSASCIIStringEncoding]);

            MOCrashError *crashError = [MOCrashError errorWithType:MOCrashErrorTypeUnrecognizedSelector
                                          infos:@{
                                              MOCrashErrorUnrecognizedSel_Reason:[NSString stringWithFormat:@"UNRecognized Selector:'%@' sent to instance %@",NSStringFromSelector(aSelector),NSStringFromClass(self.class)],
//                                              MOCrashErrorUnrecognizedSel_VC:vcClassName == nil?([[MOCrashDegradeAssist Assist]topViewController] == nil?@"":[[MOCrashDegradeAssist Assist]topViewController]):vcClassName,
                                              MOCrashErrorCallStackSymbols:callStackSymbolsArr
                                          }];
            if (_showDebugView) {
                [[MOCrashDebugView sharedDebugView]addErrorInfo:crashError.errorInfos];
            }
//            [[MOCrashDegradeAssist Assist]handleError:MOCrashError];
            if (_errorHandler) {
                _errorHandler(crashError);
            }
        }
        if (!methodSignature) {
            methodSignature = [self MOCrash_methodSignatureForSelector:aSelector];
        }

        return methodSignature;

    }else{
        return [self MOCrash_methodSignatureForSelector:aSelector];
    }
}

- (void)MOCrash_forwardInvocation:(NSInvocation *)anInvocation{
    SEL selector = [anInvocation selector];
    if ([self respondsToSelector:selector]) {
        [anInvocation invokeWithTarget:self];
    }else{
        [self MOCrash_forwardInvocation:anInvocation];
    }
}



@end

#pragma mark - NSObject + KVOProtector
@interface NSObject (KVOProtector)
@end

@implementation NSObject (KVOProtector)
static void *KVOProtectorKey = &KVOProtectorKey;
static NSString *const KVOProtectorValue = @"MOCrash_KVOProtector";
static void *MOCrashKVODelegateKey = &MOCrashKVODelegateKey;

- (void)setMOCrashKVODelegate:(MOCrashKVODelegate *)MOCrashKVODelegate{
    objc_setAssociatedObject(self, MOCrashKVODelegateKey, MOCrashKVODelegate, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (MOCrashKVODelegate *)MOCrashKVODelegate{
    id MOCrashKVODelegate = objc_getAssociatedObject(self, MOCrashKVODelegateKey);
    if (MOCrashKVODelegate == nil) {
        MOCrashKVODelegate = [[MOCrashKVODelegate alloc]init];
        self.MOCrashKVODelegate = MOCrashKVODelegate;
    }
    return MOCrashKVODelegate;
}

- (void)MOCrash_addObserver:(NSObject *)observer forKeyPath:(NSString *)keyPath options:(NSKeyValueObservingOptions)options context:(void *)context{
    if (!(IsSystemClass(self.class) || isInIgnorePrefixes(self.class))) {
        __weak typeof(self) weakSelf = self;
        objc_setAssociatedObject(self, KVOProtectorKey, KVOProtectorValue, OBJC_ASSOCIATION_RETAIN);
        [self.MOCrashKVODelegate addKVOInfoToMapsWithObserver:observer forKeyPath:keyPath options:options context:context success:^{
            [weakSelf MOCrash_addObserver:weakSelf.MOCrashKVODelegate forKeyPath:keyPath options:options context:context];
        } failure:^(NSError *error) {
            NSArray *callStackSymbolsArr = [NSThread callStackSymbols];
            MOCrashError *crashError = [MOCrashError errorWithType:MOCrashErrorTypeKVO
                                                             infos:@{MOCrashErrorKVO_Reason:[NSString stringWithFormat:@"Repeated additions to the observer:%@ for the key path:'%@' from %@",observer == nil?@"":observer,keyPath,NSStringFromClass(weakSelf.class) == nil?@"":NSStringFromClass(weakSelf.class)]
                                                                                                       }];
            crashError.errorCallStackSymbols = callStackSymbolsArr;
            if (_showDebugView) {
                [[MOCrashDebugView sharedDebugView]addErrorInfo:crashError.errorInfos];
            }
            if (_errorHandler) {
                _errorHandler(crashError);
            }
        }];
    }else{
        [self MOCrash_addObserver:observer forKeyPath:keyPath options:options context:context];
    }
}

- (void)MOCrash_removeObserver:(NSObject *)observer forKeyPath:(NSString *)keyPath{
    if (!(IsSystemClass(self.class) || isInIgnorePrefixes(self.class))) {
        if ([self.MOCrashKVODelegate removeKVOInfoInMapsWithObserver:observer forKeyPath:keyPath]) {
            [self MOCrash_removeObserver:self.MOCrashKVODelegate forKeyPath:keyPath];
        }else{
            NSArray *callStackSymbolsArr = [NSThread callStackSymbols];
            NSString *reson = [NSString stringWithFormat:@"Cannot remove an observer %@ for the key path '%@' from %@ because it is not registered as an observer",observer,keyPath,NSStringFromClass(self.class) == nil?@"":NSStringFromClass(self.class)];
            MOCrashError *crashError = [MOCrashError errorWithType:MOCrashErrorTypeKVO
                                                             infos:@{MOCrashErrorKVO_Reason:reson}];
            crashError.errorCallStackSymbols = callStackSymbolsArr;

            if (_showDebugView) {
                [[MOCrashDebugView sharedDebugView]addErrorInfo:crashError.errorInfos];
            }
            if (_errorHandler) {
                _errorHandler(crashError);
            }
        }
    }else{
        [self MOCrash_removeObserver:observer forKeyPath:keyPath];
    }
}

- (void)MOCrash_removeObserver:(NSObject *)observer forKeyPath:(NSString *)keyPath context:(nullable void *)context{
    if (!(IsSystemClass(self.class) || isInIgnorePrefixes(self.class))) {
        if ([self.MOCrashKVODelegate removeKVOInfoInMapsWithObserver:observer forKeyPath:keyPath]) {
            [self MOCrash_removeObserver:self.MOCrashKVODelegate forKeyPath:keyPath];
        }else{
            NSArray *callStackSymbolsArr = [NSThread callStackSymbols];
            NSString *reson = [NSString stringWithFormat:@"Cannot remove an observer %@ for the key path '%@' from %@ because it is not registered as an observer",observer,keyPath,NSStringFromClass(self.class) == nil?@"":NSStringFromClass(self.class)];
            MOCrashError *crashError = [MOCrashError errorWithType:MOCrashErrorTypeKVO
                                                             infos:@{MOCrashErrorKVO_Reason:reson}];
            crashError.errorCallStackSymbols = callStackSymbolsArr;
            if (_showDebugView) {
                [[MOCrashDebugView sharedDebugView]addErrorInfo:crashError.errorInfos];
            }
            if (_errorHandler) {
                _errorHandler(crashError);
            }
        }
    }else{
        [self MOCrash_removeObserver:observer forKeyPath:keyPath context:context];
    }
}

- (void)MOCrashKVO_dealloc{
    if (!(IsSystemClass(self.class) || isInIgnorePrefixes(self.class))) {
        NSString *value = (NSString *)objc_getAssociatedObject(self, KVOProtectorKey);
        if ([value isEqualToString:KVOProtectorValue]) {
            NSArray *keypaths = [self.MOCrashKVODelegate getAllKeypaths];
            if (keypaths.count>0) {
                NSArray *callStackSymbolsArr = [NSThread callStackSymbols];
                NSString *reson = [NSString stringWithFormat:@"An instance %@ was deallocated while key value observers were still registered with it. The Keypaths is:'%@'",self,[keypaths componentsJoinedByString:@","]];
                MOCrashError *crashError = [MOCrashError errorWithType:MOCrashErrorTypeKVO
                                                                 infos:@{MOCrashErrorKVO_Reason:reson}];
                crashError.errorCallStackSymbols = callStackSymbolsArr;
                if (_showDebugView) {
                    [[MOCrashDebugView sharedDebugView] addErrorInfo:crashError.errorInfos];
                }
                if (_errorHandler) {
                    _errorHandler(crashError);
                }
            }
            [keypaths enumerateObjectsUsingBlock:^(NSString *keyPath, NSUInteger idx, BOOL * _Nonnull stop) {
                //错误信息
                [self MOCrash_removeObserver:self.MOCrashKVODelegate forKeyPath:keyPath];
            }];
        }
    }
    [self MOCrashKVO_dealloc];
}

@end

#pragma mark - NSNotificationCenter+NotificationProtector
static void *NSNotificationProtectorKey = &NSNotificationProtectorKey;
static NSString *const NSNotificationProtectorValue = @"MOCrash_NotificationProtector";

@interface NSNotificationCenter (NotificationProtector)
@end

#pragma mark UIViewController+NotificationProtector
@interface UIViewController (NotificationProtector)
@end

@implementation NSNotificationCenter (NotificationProtector)
- (void)MOCrash_addObserver:(id)observer selector:(SEL)aSelector name:(NSNotificationName)aName object:(id)anObject{
    objc_setAssociatedObject(observer, NSNotificationProtectorKey, NSNotificationProtectorValue, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [self MOCrash_addObserver:observer selector:aSelector name:aName object:anObject];
}

@end

@implementation UIViewController (NotificationProtector)
- (void)MOCrash_dealloc{
    NSString *value = (NSString *)objc_getAssociatedObject(self, NSNotificationProtectorKey);
    if ([value isEqualToString:NSNotificationProtectorValue]) {
        [[NSNotificationCenter defaultCenter] removeObserver:self];
    }
    [self MOCrash_dealloc];
}

@end

#pragma mark - NSTimer+TimerProtector
@interface NSTimer (TimerProtector)

@end

@implementation NSTimer (TimerProtector)

+ (NSTimer *)MOCrash_scheduledTimerWithTimeInterval:(NSTimeInterval)ti target:(id)aTarget selector:(SEL)aSelector userInfo:(id)userInfo repeats:(BOOL)yesOrNo{
    if (yesOrNo == NO) {
        return [self MOCrash_scheduledTimerWithTimeInterval:ti target:aTarget selector:aSelector userInfo:userInfo repeats:yesOrNo];
    }else{
        if (!(IsSystemClass([aTarget class]) || isInIgnorePrefixes([aTarget class]))) {
            MOCrashTimerExcTarget *subtarget = [MOCrashTimerExcTarget targetWithTimeInterval:ti target:aTarget selector:aSelector userInfo:userInfo repeats:yesOrNo catchErrorHandler:^(MOCrashError *error) {
                if (_showDebugView) {
                    [[MOCrashDebugView sharedDebugView]addErrorInfo:error.errorInfos];
                }
                if (_errorHandler) {
                    _errorHandler(error);
                }
            }];
            return [self MOCrash_scheduledTimerWithTimeInterval:ti target:subtarget selector:NSSelectorFromString(@"fireProxyTimer:") userInfo:userInfo repeats:yesOrNo];
        }else{
            return [self MOCrash_scheduledTimerWithTimeInterval:ti target:aTarget selector:aSelector userInfo:userInfo repeats:yesOrNo];
        }
    }
}

+ (NSTimer *)MOCrash_timerWithTimeInterval:(NSTimeInterval)ti target:(id)aTarget selector:(SEL)aSelector userInfo:(id)userInfo repeats:(BOOL)yesOrNo{
    if (yesOrNo == NO) {
        return [self MOCrash_timerWithTimeInterval:ti target:aTarget selector:aSelector userInfo:userInfo repeats:yesOrNo];
    }else{
        if (!(IsSystemClass([aTarget class]) || isInIgnorePrefixes([aTarget class]))) {
            MOCrashTimerExcTarget *subtarget = [MOCrashTimerExcTarget targetWithTimeInterval:ti target:aTarget selector:aSelector userInfo:userInfo repeats:yesOrNo catchErrorHandler:^(MOCrashError *error) {
                if (_showDebugView) {
                    [[MOCrashDebugView sharedDebugView]addErrorInfo:error.errorInfos];
                }
                if (_errorHandler) {
                    _errorHandler(error);
                }        }];
            return [self MOCrash_timerWithTimeInterval:ti target:subtarget selector:NSSelectorFromString(@"fireProxyTimer:") userInfo:userInfo repeats:yesOrNo];
        }else{
            return [self MOCrash_timerWithTimeInterval:ti target:aTarget selector:aSelector userInfo:userInfo repeats:yesOrNo];
        }
    }
}

@end


#pragma mark -
#pragma mark - MOCrash

@implementation MOCrash

+ (void)load{
    IMP maping_ForwardingTarget_IMP = class_getMethodImplementation([MOCrash class], @selector(MOCrash_mappingForwardingTargetForSelectorMethod));
    IMP KVO_IMP = class_getMethodImplementation([NSObject class], @selector(addObserver:forKeyPath:options:context:));
    IMP maping_Timer_IMP = class_getMethodImplementation([MOCrash class], @selector(MOCrash_mappingTimerMethod));
    IMP notification_IMP = class_getMethodImplementation([NSNotificationCenter class], @selector(addObserver:selector:name:object:));
    IMP mapping_Containers_IMP = class_getMethodImplementation([MOCrash class], @selector(MOCrash_mappingContainersMethods));
    impList = malloc(sizeof(struct MOIMPNode));
    impList->next = NULL;
    MOCrash_InsertIMPToList(impList, maping_ForwardingTarget_IMP);
    MOCrash_InsertIMPToList(impList, KVO_IMP);
    MOCrash_InsertIMPToList(impList, maping_Timer_IMP);
    MOCrash_InsertIMPToList(impList, notification_IMP);
    MOCrash_InsertIMPToList(impList, mapping_Containers_IMP);
}

+ (void)openCrashProtector:(MOCrashType)crashType {
    [self filterProtectionsOn:crashType operation:YES];
}

+ (void)openCrashProtector:(MOCrashType)crashType catchErrorHandler:(void (^)(MOCrashError * _Nullable))errorHandler {
    _errorHandler = errorHandler;
    if (crashType > (1<<4)) {
        [self exchangeMethodWithType:MOCrashTypeContainers];
        crashType -= (1<<4);
    }
    if (crashType > (1<<3) && crashType != MOCrashTypeContainers) {
        [self exchangeMethodWithType:MOCrashTypeTimer];
        crashType -= (1<<3) ;
    }
    switch ((long)crashType) {
        case MOCrashTypeUnrecognizedSelector:
        case MOCrashTypeKVO:
        case MOCrashTypeNotification:
        case MOCrashTypeTimer:
        case MOCrashTypeContainers:
        case MOCrashTypeAll:
        {
            [self exchangeMethodWithType:crashType];
        }
            break;
        case 3:
        {
            [self exchangeMethodWithType:MOCrashTypeUnrecognizedSelector];
            [self exchangeMethodWithType:MOCrashTypeKVO];
        }
            break;
        case 5:
        {
            [self exchangeMethodWithType:MOCrashTypeUnrecognizedSelector];
            [self exchangeMethodWithType:MOCrashTypeNotification];
        }
            break;
        case 6:
        {
            [self exchangeMethodWithType:MOCrashTypeKVO];
            [self exchangeMethodWithType:MOCrashTypeNotification];
        }
            break;
        case 7:
        {
            [self exchangeMethodWithType:MOCrashTypeUnrecognizedSelector];
            [self exchangeMethodWithType:MOCrashTypeKVO];
            [self exchangeMethodWithType:MOCrashTypeNotification];
        }
            break;
    }
}

+ (void)closeCrashProtector:(MOCrashType)crashType {
    [self filterProtectionsOn:crashType operation:NO];
}

+ (void)ignoreProtectionsOnClassesWithPrefix:(NSArray *)ignorePrefixes {
    _ignorePrefixes = ignorePrefixes;
}

+ (void)showDebugView{
    _showDebugView = YES;
    [MOCrashDebugView sharedDebugView].hidden = NO;
}

+ (void)hideDebugView{
    _showDebugView = NO;
    [MOCrashDebugView sharedDebugView].hidden = YES;
}


+ (void)filterProtectionsOn:(MOCrashType)crashType operation:(BOOL)openOperation {
   IMP imp;
   if (crashType > (1<<4)) {
       imp = class_getMethodImplementation([MOCrash class], @selector(MOCrash_mappingContainersMethods));
       [self filterProtectionsOn:MOCrashTypeContainers protectionName:@"Containers" operation:openOperation imp:imp];
       crashType -= (1<<4) ;
   }
   if (crashType > (1<<3) && crashType != MOCrashTypeContainers) {
       imp = class_getMethodImplementation([MOCrash class], @selector(MOCrash_mappingTimerMethod));
       [self filterProtectionsOn:MOCrashTypeTimer protectionName:@"Timer" operation:openOperation imp:imp];
       crashType -= (1<<3) ;
   }
   switch (crashType) {
       case MOCrashTypeUnrecognizedSelector:
           imp = class_getMethodImplementation([MOCrash class], @selector(MOCrash_mappingForwardingTargetForSelectorMethod));
           [self filterProtectionsOn:crashType protectionName:@"UnrecognizedSelector" operation:openOperation imp:imp];
           break;
           
       case MOCrashTypeKVO:
           imp = class_getMethodImplementation([NSObject class], @selector(addObserver:forKeyPath:options:context:));
           [self filterProtectionsOn:crashType protectionName:@"KVO" operation:openOperation imp:imp];
           break;
       case MOCrashTypeNotification:
           imp = class_getMethodImplementation([NSNotificationCenter class], @selector(addObserver:selector:name:object:));
           [self filterProtectionsOn:crashType protectionName:@"Notification" operation:openOperation imp:imp];
           break;
       case MOCrashTypeTimer:
           imp = class_getMethodImplementation([MOCrash class], @selector(MOCrash_mappingTimerMethod));
           [self filterProtectionsOn:crashType protectionName:@"Timer" operation:openOperation imp:imp];
           break;
       case MOCrashTypeContainers:
           imp = class_getMethodImplementation([MOCrash class], @selector(MOCrash_mappingContainersMethods));
           [self filterProtectionsOn:crashType protectionName:@"Containers" operation:openOperation imp:imp];
           break;
       case MOCrashTypeAll:
           [self filterProtectionsOn:MOCrashTypeUnrecognizedSelector protectionName:@"UnrecognizedSelector" operation:openOperation imp:class_getMethodImplementation([MOCrash class], @selector(MOCrash_mappingForwardingTargetForSelectorMethod))];
           [self filterProtectionsOn:MOCrashTypeKVO protectionName:@"KVO" operation:openOperation imp:class_getMethodImplementation([NSObject class], @selector(addObserver:forKeyPath:options:context:))];
           [self filterProtectionsOn:MOCrashTypeNotification protectionName:@"Notification" operation:openOperation imp:class_getMethodImplementation([NSNotificationCenter class], @selector(addObserver:selector:name:object:))];
           [self filterProtectionsOn:MOCrashTypeTimer protectionName:@"Timer" operation:openOperation imp:class_getMethodImplementation([MOCrash class], @selector(MOCrash_mappingTimerMethod))];
   }
}

+ (void)filterProtectionsOn:(MOCrashType)crashType protectionName:(NSString *)protectionName operation:(BOOL)openOperation imp:(IMP)imp {
   if (openOperation) {//开启
       if (MOCrash_ImpExistInList(impList, imp)) {//存在该imp，说明没有被交换，此时应该进行交换
           NSLog(@"开启保护:%@",protectionName);
           [self openCrashProtector:crashType catchErrorHandler:nil];
       }else{//说明此时已经被交换过了，不需要再次进行交换，空处理即可。
           NSString * duplicateProtection = [NSString stringWithFormat:@"[%@] Is Already In The Protection State And Do not Need To Open This Protection mode again",protectionName];
           [[MOCrashDebugView sharedDebugView]addErrorInfo:@{@"waring":duplicateProtection}];
       }
   }else{             //关闭防护
       if (!MOCrash_ImpExistInList(impList, imp)) {//如果此时不存在该imp,说明发生过方法交换，此时应该进行再次交换，已关闭崩溃保护
           NSLog(@"关闭保护:%@",protectionName);
           [self openCrashProtector:crashType catchErrorHandler:nil];
       }else{//说明该方法没有被交换，即没有列在保护名单里，空处理即可
           NSString * duplicateClose = [NSString stringWithFormat:@"[%@] Is Not In The Protection State Before And Don't Need To Close This Protection Again",protectionName];
           [[MOCrashDebugView sharedDebugView]addErrorInfo:@{@"waring":duplicateClose}];
       }
   }
}

+ (void)exchangeMethodWithType:(MOCrashType)crashType{
    switch (crashType) {
        case MOCrashTypeUnrecognizedSelector:
        {
//            MOCrash_EXChangeInstanceMethod([NSObject class], @selector(forwardingTargetForSelector:), [NSObject class], @selector(MOCrash_forwardingTargetForSelector:));
//            MOCrash_EXChangeInstanceMethod([MOCrash class], @selector(MOCrash_mappingForwardingTargetForSelectorMethod), [MOCrash class], @selector(MOCrash_excMappingForwardingTargetForSelectorMethod));
            
            MOCrash_EXChangeInstanceMethod([NSObject class], @selector(methodSignatureForSelector:), [NSObject class], @selector(MOCrash_methodSignatureForSelector:));
            MOCrash_EXChangeInstanceMethod([NSObject class], @selector(forwardInvocation:), [NSObject class], @selector(MOCrash_forwardInvocation:));

            
        }
            break;
    case MOCrashTypeKVO:
        {
            MOCrash_EXChangeInstanceMethod([NSObject class], @selector(addObserver:forKeyPath:options:context:), [NSObject class], @selector(MOCrash_addObserver:forKeyPath:options:context:));
            MOCrash_EXChangeInstanceMethod([NSObject class], @selector(removeObserver:forKeyPath:), [NSObject class], @selector(MOCrash_removeObserver:forKeyPath:));
            MOCrash_EXChangeInstanceMethod([NSObject class], @selector(removeObserver:forKeyPath:context:), [NSObject class], @selector(MOCrash_removeObserver:forKeyPath:context:));
            MOCrash_EXChangeInstanceMethod([NSObject class], NSSelectorFromString(@"dealloc"), [NSObject class], @selector(MOCrashKVO_dealloc));
        }
        break;
        
    case MOCrashTypeNotification:
        {
            MOCrash_EXChangeInstanceMethod([NSNotificationCenter class], @selector(addObserver:selector:name:object:), [NSNotificationCenter class], @selector(MOCrash_addObserver:selector:name:object:));
            MOCrash_EXChangeInstanceMethod([UIViewController class], NSSelectorFromString(@"dealloc"), [UIViewController class], NSSelectorFromString(@"MOCrash_dealloc"));
        }
        break;
    case MOCrashTypeTimer:
        {
            MOCrash_EXChangeClassMethod([NSTimer class], @selector(scheduledTimerWithTimeInterval:target:selector:userInfo:repeats:),  @selector(MOCrash_scheduledTimerWithTimeInterval:target:selector:userInfo:repeats:));
            MOCrash_EXChangeClassMethod([NSTimer class], @selector(timerWithTimeInterval:target:selector:userInfo:repeats:), @selector(MOCrash_timerWithTimeInterval:target:selector:userInfo:repeats:));
            MOCrash_EXChangeInstanceMethod([MOCrash class], @selector(MOCrash_mappingTimerMethod), [MOCrash class], @selector(MOCrash_excMappingTimerMethod));
        }
        break;
            
    case MOCrashTypeContainers:
    {
        /*containes*/
        [MOCrashContainers MOCrashExchangeContainersMethodsWithCatchErrorHandler:^(MOCrashError *error) {
            if (_showDebugView) {
                [[MOCrashDebugView sharedDebugView]addErrorInfo:error.errorInfos];
            }
            if (_errorHandler) {
                _errorHandler(error);
            }
        }];
        MOCrash_EXChangeInstanceMethod([MOCrash class], @selector(MOCrash_mappingContainersMethods), [MOCrash class], @selector(MOCrash_excMappingContainersMethods));
        
    }
        break;
    case MOCrashTypeAll:
        {
            MOCrash_EXChangeInstanceMethod([NSObject class], @selector(forwardingTargetForSelector:), [NSObject class], @selector(MOCrash_forwardingTargetForSelector:));
            MOCrash_EXChangeInstanceMethod([self class], @selector(MOCrash_mappingForwardingTargetForSelectorMethod), [self class], @selector(MOCrash_excMappingForwardingTargetForSelectorMethod));
            MOCrash_EXChangeInstanceMethod([NSObject class], @selector(addObserver:forKeyPath:options:context:), [NSObject class], @selector(MOCrash_addObserver:forKeyPath:options:context:));
            MOCrash_EXChangeInstanceMethod([NSObject class], @selector(removeObserver:forKeyPath:), [NSObject class], @selector(MOCrash_removeObserver:forKeyPath:));
            MOCrash_EXChangeInstanceMethod([NSObject class], @selector(removeObserver:forKeyPath:context:), [NSObject class], @selector(MOCrash_removeObserver:forKeyPath:context:));
            MOCrash_EXChangeInstanceMethod([NSObject class], NSSelectorFromString(@"dealloc"), [NSObject class], @selector(MOCrashKVO_dealloc));
            MOCrash_EXChangeInstanceMethod([NSNotificationCenter class], @selector(addObserver:selector:name:object:), [NSNotificationCenter class], @selector(MOCrash_addObserver:selector:name:object:));
            MOCrash_EXChangeInstanceMethod([UIViewController class], NSSelectorFromString(@"dealloc"), [UIViewController class], NSSelectorFromString(@"MOCrash_dealloc"));
            MOCrash_EXChangeClassMethod([NSTimer class], @selector(scheduledTimerWithTimeInterval:target:selector:userInfo:repeats:),  @selector(MOCrash_scheduledTimerWithTimeInterval:target:selector:userInfo:repeats:));
            MOCrash_EXChangeClassMethod([NSTimer class], @selector(timerWithTimeInterval:target:selector:userInfo:repeats:), @selector(MOCrash_timerWithTimeInterval:target:selector:userInfo:repeats:));
            MOCrash_EXChangeInstanceMethod([self class], @selector(MOCrash_mappingTimerMethod), [self class], @selector(MOCrash_excMappingTimerMethod));
            /*containers*/
            [MOCrashContainers MOCrashExchangeContainersMethodsWithCatchErrorHandler:^(MOCrashError *error) {
                if (_showDebugView) {
                    [[MOCrashDebugView sharedDebugView]addErrorInfo:error.errorInfos];
                }
                if (_errorHandler) {
                    _errorHandler(error);
                }
            }];
            MOCrash_EXChangeInstanceMethod([MOCrash class], @selector(MOCrash_mappingContainersMethods), [MOCrash class], @selector(MOCrash_excMappingContainersMethods));
        }
        break;
    }
}

#pragma mark libobjc.A.dylib IMP映射
/**
 NSObject ForwardingTargetForSelector方法的映射
 */
- (void)MOCrash_mappingForwardingTargetForSelectorMethod {
    NSLog(@"");
}

- (void)MOCrash_excMappingForwardingTargetForSelectorMethod {
    NSLog(@"");
}

/**
 NSTimer  scheduledTimerWithTimeInterval:target:selector:userInfo:repeats:方法的映射
 */
- (void)MOCrash_mappingTimerMethod {
}

- (void)MOCrash_excMappingTimerMethod {
}

#pragma mark Containers IMP映射
- (void)MOCrash_mappingContainersMethods {
}

- (void)MOCrash_excMappingContainersMethods {
}

@end

