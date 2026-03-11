//
//  GCAccostListModel.h
//  AFBrowser
//
//  Created by pst on 2022/5/13.
//

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>

@interface TCYGCAccostItemModel : NSObject

@property (nonatomic, assign)int  rId;
/** 搭讪语类型 */
@property (nonatomic, assign)GCAccostType  type;

/** 搭讪内容 文本/语音地址 图片地址*/
@property (nonatomic, strong)NSString  *content;

/** 语音时长(毫秒) */
@property (nonatomic, assign)int32_t  duration;

/** 搭讪语审核状态 */
@property (nonatomic, assign)GCAccostStatuType  status;

@property (nonatomic ,assign)CGSize wordSize;

@property (nonatomic, strong)UIImage *contentImage;

@property (nonatomic, assign)BOOL choiceStatus;

- (CGFloat)cellHeight;

@end

@interface GCAccostListModel : NSObject

// 列表
@property (nonatomic, strong) NSMutableArray<GCAccostItemModel *> *pickup;

@end


