//
//  GCCompereView.h
//  GCRoom
//
//  Created by xqh on 2022/6/17.
//
//  主持人视图

#import <UIKit/UIKit.h>

@class GCUserModel,GCRoomMicModel,QX9_GCCompereView_MY7;

typedef NS_ENUM(NSUInteger, GCCompereViewType) {
    GCCompereViewType_None,
    GCCompereViewType_Paipai,///<拍拍房
    GCCompereViewType_Dating,///< 相亲房
};

@protocol QX9_GCCompereViewDelegate_MY7 <NSObject>


/// 点击主持人位
/// @param compereView view
/// @param compere 主持人 （可能为空）
- (void)compereView:(QX9_GCCompereView_MY7 *)compereView didSelectCompereAvatar:(GCUserModel *)compere;

@end

@interface QX9_GCCompereView_MY7 : UIView

@property (nonatomic, weak) id<QX9_GCCompereViewDelegate_MY7> delegate;

///主持人
@property (nonatomic, strong) GCRoomMicModel *compere;
///步骤
@property (nonatomic, assign) int step;


- (id)init __attribute__((unavailable("init not available, call initWithType: instead")));
- (id)new __attribute__((unavailable("new not available, call initWithType: instead")));

- (instancetype)initWithType:(GCCompereViewType)type;



@end

