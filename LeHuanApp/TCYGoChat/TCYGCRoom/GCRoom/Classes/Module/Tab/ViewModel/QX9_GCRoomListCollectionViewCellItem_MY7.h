//
//  GCRoomListCollectionViewCellItem.h
//  Pods
//
//  Created by HuanZheng on 2022/6/20.
//
// GCRoomListCollectionViewCell viewModel

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRoomListCollectionViewCellItem_MY7 : NSObject
//id 目前为房间id
@property (nonatomic, assign) int64_t itemId;
//房间名字
@property (nonatomic, copy) NSString *name;
//房间头像
@property (nonatomic, copy) NSString *iconUrl;
//在线用户头像
@property (nonatomic, copy) NSArray<NSString *> *avatarUrls;
//在线人数
@property (nonatomic, assign) NSInteger onlineNums;
//状态文案
@property (nonatomic, copy) NSString *statusText;
//状态 1-拍卖中 0-默认状态
@property (nonatomic, assign) NSInteger status;
//悬浮图片名称
@property (nonatomic, copy) NSString *suspendImgName;
//序号
@property (nonatomic, assign) NSInteger index;
//背景色
@property (nonatomic, copy, readonly) NSString *bgColorStr;
//点击回调
@property (nonatomic, copy) void(^didSelectHandler)(QX9_GCRoomListCollectionViewCellItem_MY7 *item);

@end

NS_ASSUME_NONNULL_END
