//
//  GCUnreadConfig.m
//  GCPublic
//
//  Created by HuanZheng on 2022/3/2.
//


#import "GCUnreadConfig.h"
#import "GCUnreadNode.h"

@interface GCUnreadConfig ()

@end

@implementation GCUnreadConfig

- (void)registerNodes {
    GCUnreadNode *rootNode = [[GCUnreadNode alloc] init];
    rootNode.type = GCBadgeTypeNumber;
    rootNode.businessType = GCUnreadBusinessTypeRoot;
    //5个tab
    [rootNode.childNodes addObject:[self homeNode]];
    [rootNode.childNodes addObject:[self momentNode]];
    [rootNode.childNodes addObject:[self IMNode]];
    [rootNode.childNodes addObject:[self mineNode]];
    
    //其他红点
    [rootNode.childNodes addObject:[self otherNode]];
    
    self.rootNode = rootNode;
}

/// 发现节点
- (GCUnreadNode *)homeNode {
    GCUnreadNode *homeNode = [[GCUnreadNode alloc] initWithBusinessType:GCUnreadBusinessTypeHome];
    homeNode.superNode = self.rootNode;
    return homeNode;
}

/// 动态节点
- (GCUnreadNode *)momentNode {
    GCUnreadNode *momentNode = [[GCUnreadNode alloc] initWithBusinessType:GCUnreadBusinessTypeMoment];
    momentNode.superNode = self.rootNode;
    //动态通知
    GCUnreadNode *notifyNode = [[GCUnreadNode alloc] initWithBusinessType:GCUnreadBusinessTypeMomentNotify];
    notifyNode.superNode = momentNode;
    notifyNode.needCache = YES;
    [momentNode.childNodes addObject:notifyNode];
    //关注列表
    GCUnreadNode *attentionNode = [[GCUnreadNode alloc] initWithBusinessType:GCUnreadBusinessTypeMomentAttention];
    attentionNode.superNode = momentNode;
    attentionNode.needCache = YES;
    [momentNode.childNodes addObject:attentionNode];
    
    return momentNode;
}

/// 消息节点
- (GCUnreadNode *)IMNode {
    GCUnreadNode *IMNode = [[GCUnreadNode alloc] initWithBusinessType:GCUnreadBusinessTypeIM];
    IMNode.superNode = self.rootNode;
    return IMNode;
}

/// 我的节点
- (GCUnreadNode *)mineNode {
    GCUnreadNode *mineNode = [[GCUnreadNode alloc] initWithBusinessType:GCUnreadBusinessTypeMine];
    mineNode.superNode = self.rootNode;
    
    //看过我的
    GCUnreadNode *attentionNode = [[GCUnreadNode alloc] initWithBusinessType:GCUnreadBusinessTypeMineVisitMeAttention];
    attentionNode.superNode = mineNode;
    [mineNode.childNodes addObject:attentionNode];
    return mineNode;
}

/// 其他红点
- (GCUnreadNode *)otherNode {
    GCUnreadNode *otherNode = [[GCUnreadNode alloc] initWithBusinessType:GCUnreadBusinessTypeOther];
    otherNode.superNode = self.rootNode;
    //
    return otherNode;
}

@end
