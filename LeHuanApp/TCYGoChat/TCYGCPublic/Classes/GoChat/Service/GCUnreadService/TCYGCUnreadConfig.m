//
//  GCUnreadConfig.m
//  GCPublic
//
//  Created by HuanZheng on 2022/3/2.
//


#import "TCYGCUnreadConfig.h"
#import "GCUnreadNode.h"

@interface TCYGCUnreadConfig ()

@end

@implementation TCYGCUnreadConfig

- (void)registerNodes {
    GCUnreadNode *rootNode = [[GCUnreadNode alloc] init];
    rootNode.type = GCBadgeTypeNumber;
    rootNode.businessType = GCUnreadBusinessTypeRoot;
    //5个tab
    [rootNode.childNodes addObject:[self homeNode]];
    [rootNode.childNodes addObject:[self momentNode]];
    [rootNode.childNodes addObject:[self IMNode]];
    [rootNode.childNodes addObject:[self mineNode]];
    [rootNode.childNodes addObject:[self roomNode]];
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

/// 交友互动节点
- (GCUnreadNode *)roomNode {
    GCUnreadNode *roomNode = [[GCUnreadNode alloc] initWithBusinessType:GCUnreadBusinessTypeRoom];
    roomNode.superNode = self.rootNode;
    return roomNode;
}

/// 消息节点
- (GCUnreadNode *)IMNode {
    GCUnreadNode *IMNode = [[GCUnreadNode alloc] initWithBusinessType:GCUnreadBusinessTypeIM];
    IMNode.superNode = self.rootNode;
    //聊天列表
    GCUnreadNode *chatNode = [[GCUnreadNode alloc] initWithBusinessType:GCUnreadBusinessTypeIMChat];
    chatNode.superNode = IMNode;
    [IMNode.childNodes addObject:chatNode];
    //聊天广场
    GCUnreadNode *squareNode = [[GCUnreadNode alloc] initWithBusinessType:GCUnreadBusinessTypeIMSquare];
    squareNode.superNode = IMNode;
    [IMNode.childNodes addObject:squareNode];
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
