//
//  GCMomentBaseCellItem.h
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/19.
//
// 动态列表cellItem 基类

#import <Foundation/Foundation.h>
#import "TCYGCMomentInteracViewModel.h"
#import "GCUserModel.h"

@class QX9_GCMomentBaseCell_MY7;

typedef NS_ENUM(NSUInteger, GCMomentListCellType) {
    GCMomentListCellTypeDefault, //无 中间部分
    GCMomentListCellTypePhoto,   //图片类型
    GCMomentListCellTypeVideo,   //视频类型
    GCMomentListCellTypeSignature,//签名类型
};

typedef NS_ENUM(NSUInteger, GCMomentListCellLocation) {
    GCMomentListCellLocation_HomeList, //首页列表页面
    GCMomentListCellLocation_Detail,   //详情页面
    GCMomentListCellLocation_OtherUser,   //其他用户动态
};

NS_ASSUME_NONNULL_BEGIN

@interface TCYGCMomentBaseCellItem : NSObject
//处在表中第几个
@property (nonatomic, assign) int index;
//对应的cell
@property (nonatomic, weak) QX9_GCMomentBaseCell_MY7 *cell;
//动态id
@property (nonatomic, assign) int64_t momentId;
//用户id
@property (nonatomic, assign) int64_t userId;
//动态类型
@property (nonatomic, assign) GCMomentListCellType type;
//头像
@property (nonatomic, copy) NSString *avatarUrl;
//昵称
@property (nonatomic, copy) NSString *nickName;
//是否为男性
@property (nonatomic, assign) BOOL isMale;
//是否通过实名认证
@property (nonatomic, assign) BOOL passRealName;
//是否通过真人认证
@property (nonatomic, assign) BOOL passRealPerson;
//是否已经点赞
@property (nonatomic, assign) BOOL isPraised;
//是否已经喜欢
@property (nonatomic, assign) BOOL isLiked;
//是否展示心动icon
@property (nonatomic, assign) BOOL showLikeView;
//年龄
@property (nonatomic, copy) NSString *age;
//文本内容
@property (nonatomic, copy, nullable) NSString *textContent;
//是否显示红名
@property (nonatomic, assign) BOOL showRedName;
//贵族等级icon
@property (nonatomic, copy) NSString *nobleIconUrl;
//发布时间
@property (nonatomic, copy) NSString *publishTime;
//点赞数
@property (nonatomic, assign) NSUInteger praiseNum;
//点赞view model
@property (nonatomic, strong, readonly) GCMomentInteracViewModel *praiseModel;
//评论数
@property (nonatomic, assign) NSUInteger commentNum;
//评论view model
@property (nonatomic, strong, readonly) GCMomentInteracViewModel *commentModel;
//转发数
@property (nonatomic, assign) NSUInteger forwardNum;
//转发view model
@property (nonatomic, strong, readonly) GCMomentInteracViewModel *forwardModel;
//是否展示分割线
@property (nonatomic, assign) BOOL isShowLine;
//头像点击回调
@property (nonatomic, copy) void(^avatarClickHandler)(id item);
//点赞回调
@property (nonatomic, copy) void(^praiseClickHandler)(id item);
//评论回调
@property (nonatomic, copy) void(^commentClickHandler)(id item);
//转发回调
@property (nonatomic, copy) void(^forwardClickHandler)(id item);
//内容点击回调
@property (nonatomic, copy) void(^didSelectHandler)(id item);
//心动点击回调
@property (nonatomic, copy) void(^likeClickHandler)(id item);

@property (nonatomic, strong)GCUserOnlineItem *onlineItem;

// cell 所处的位置
@property (nonatomic, assign)GCMomentListCellLocation cellLocation;

/// 初始化
/// @param momentId 动态id
/// @param userId 用户ID
- (instancetype)initWithMomentId:(int64_t)momentId userId:(int64_t)userId;

//刷新cell
- (void)reloadCell;

/// 计算cell高度
- (CGFloat)calculateCellHeight;

/// 获取当前item处于tableView中的页码
- (int)pageNum;

@end

NS_ASSUME_NONNULL_END
