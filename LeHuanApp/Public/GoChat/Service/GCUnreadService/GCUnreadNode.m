//
//  GCUnreadNode.m
//  GCPublic
//
//  Created by HuanZheng on 2022/3/2.
//

#import "GCUnreadNode.h"
#import "GCDefines_Macro.h"

#import "NSObject+YYModel.h"
#import "YYTextWeakProxy.h"

@interface GCUnreadNode ()
@property (nonatomic, strong) NSMutableSet *observers;
@end

@implementation GCUnreadNode

- (void)dealloc {
    LHLog(@"node dealloc");
}

/// 初始化
- (instancetype)initWithBusinessType:(GCUnreadBusinessType)businessType {
    self = [super init];
    if (self) {
        _businessType = businessType;
    }
    return self;
}

/// 从某个节点开始获取对应业务类型的子节点
- (GCUnreadNode *)getNodeWithBusinessType:(GCUnreadBusinessType)businessType {
    GCUnreadNode *node = nil;
    if (self.businessType == businessType) {
        return self;
    }
    for (GCUnreadNode *tmpNode in self.childNodes) {
        node = [tmpNode getNodeWithBusinessType:businessType];
        if (node) {
            break;
        }
    }
    return node;
}

/// 刷新节点
/// @param businessType 业务类型
/// @param badgeType 红点类型
/// @param num 未读数
/// @param rootNode root节点
+ (void)updateWithBusinessType:(GCUnreadBusinessType)businessType
                     badgeType:(GCBadgeType)badgeType
                           num:(NSUInteger)num
                      rootNode:(GCUnreadNode *)rootNode {
    if(businessType == GCUnreadBusinessTypeIMChat ||businessType ==   GCUnreadBusinessTypeIM){
        GCUnreadNode *node = [rootNode getNodeWithBusinessType:businessType];
        if (!node) {
            LHLog(@"Target node is not register(%lu)", businessType);
            return;
        }
        [node updateType:badgeType num:num];
    }else{
        LHLog(@"%ld",num);
    }
   
    

    
    LHLog(@"获取到消息未读数量%ld",num);
    
}

/// 更新节点数据
/// @param badgeType 红点类型
/// @param num 未读数
/// @discussion 会联动更新其父节点
- (void)updateType:(GCBadgeType)badgeType num:(NSUInteger)num {
    
    self.type = badgeType;
    self.num = num;
    [self cacheIfNeed];
    [self changeNum];
    [self notifyUpdate];
    if (!self.superNode) {
        return;
    }
    GCBadgeType type = GCBadgeTypeNone;
    NSUInteger superNum = 0;
    BOOL hasRedDot = NO;
    for (GCUnreadNode *node in self.superNode.childNodes) {
        if (node.type == GCBadgeTypeNumber) {
            superNum += node.num;
        }else if (node.type == GCBadgeTypeRedDot) {
            hasRedDot = YES;
        }
    }
    if (superNum > 0) {
        type = GCBadgeTypeNumber;
    } else if (hasRedDot) {
        type = GCBadgeTypeRedDot;
    }
    [self.superNode updateType:type num:superNum];
    
    
    
    
}

- (void)changeNum{
   
}



/// 添加监听者
- (void)addNodeObserver:(id<GCUnreadUpdateProtocol>)observer {
    if (!observer) {
        return;
    }
    if ([self.observers containsObject:observer]) {
        return;
    }
    for (YYTextWeakProxy *proxy in self.observers) {
        if (proxy.target == observer) {
            return;
        }
    }
    YYTextWeakProxy *proxy = [YYTextWeakProxy proxyWithTarget:observer];
    [self.observers addObject:proxy];
}

/// 移除监听者
- (void)removeNodeObserver:(id)observer {
    if (!observer) {
        return;
    }
    [self.observers removeObject:observer];
}

/// 通知更新
- (void)notifyUpdate {
    
    
    NSMutableArray *needDelArray = [NSMutableArray array];
    [self.observers enumerateObjectsUsingBlock:^(id  _Nonnull obj, BOOL * _Nonnull stop) {
        if ([obj conformsToProtocol:@protocol(GCUnreadUpdateProtocol)]) {
            [obj unreadNodeUpdate:self];
        } else {
            //对象已经被释放，需要自动清除
            [needDelArray addObject:obj];
        }
    }];
    [needDelArray enumerateObjectsUsingBlock:^(id  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        [self removeNodeObserver:obj];
    }];
}

/// 缓存自身，如果需要的话
- (void)cacheIfNeed {
    if (!self.needCache) {
        return;
    }
    NSMutableDictionary *dic = [NSMutableDictionary dictionaryWithDictionary:MWCache.unreadInfos];
    [dic setObject:[self cacheJsonContent] forKey:@(self.businessType)];
    MWCache.unreadInfos = dic;
}

/// 返回缓存到硬盘的内容
- (NSString *)cacheJsonContent {
    NSDictionary *dic = @{@"type":@(self.type), @"num":@(self.num)};
    return [dic yy_modelToJSONString];
}

#pragma mark - Getter

- (NSMutableArray<GCUnreadNode *> *)childNodes {
    if (!_childNodes) {
        _childNodes = [NSMutableArray array];
    }
    return _childNodes;
}

- (NSMutableSet *)observers {
    if (!_observers) {
        _observers = [NSMutableSet set];
    }
    return _observers;
}

@end
