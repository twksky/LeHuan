//
//  GCChatRoomDetailHeaderView.h
//  AFBrowser
//
//  Created by Yufei on 2022/2/10.
//
// 聊天室 详情头部view

#import <UIKit/UIKit.h>
#import <GCPublic/GCFamilyDetailModel.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatRoomDetailHeaderView_MY7 : UIView

- (void)setData:(GCFamilyDetailModel *)data;

/// 公告更多
@property (nonatomic, copy) void(^moreDesBlk)(NSString * infoStr);

/// 周威望点击
@property (nonatomic, copy) void(^weekRankBlk)(int64_t familyId);

/// 总威望点击
@property (nonatomic, copy) void(^totalRankBlk)(int64_t familyId);

@end

NS_ASSUME_NONNULL_END
