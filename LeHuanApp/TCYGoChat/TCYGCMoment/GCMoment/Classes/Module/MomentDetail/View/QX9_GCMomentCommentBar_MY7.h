//
//  GCMomentCommentBar.h
//  Pods
//
//  Created by HuanZheng on 2022/2/15.
//
// 动态详情评论入口

#import <UIKit/UIKit.h>

@class QX9_GCMomentCommentModel_MY7;

@interface QX9_GCMomentCommentBar_MY7 : UIView
//发送评论回调
@property (nonatomic, copy) void(^addCommentHandler)(NSString *content, QX9_GCMomentCommentModel_MY7 *relationComment);
//和某条评论的关联数据
@property (nonatomic, strong) QX9_GCMomentCommentModel_MY7 *relationComment;
//是否需要上报埋点
@property (nonatomic, assign) BOOL isNeedTrack;

/// 对某条评论进行回复
/// @param model 直接回复可以传nil
- (void)startInputWithRelationComment:(QX9_GCMomentCommentModel_MY7 * __nullable)model;

/// 停止评论
- (void)stopInputComment;

/// 评论成功
- (void)completeComment;

@end
