//
//  GCAppealCellModel.h
//  GCReport
//
//  Created by xqh on 2022/3/7.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSUInteger, GCAppealCellType) {
    GCAppealCellType_Normal,
    GCAppealCellType_InputNum,
    GCAppealCellType_InputNoEmoji,
    GCAppealCellType_IdCard,
    GCAppealCellType_Reason,
};

@interface QX9_GCAppealCellModel_MY7 : NSObject


@property (nonatomic, copy) NSString *title;

@property (nonatomic, copy) NSString *desc;

@property (nonatomic, assign) GCAppealCellType type;

@property (nonatomic, copy) NSString *inputStr;

@property (nonatomic, strong) NSMutableArray *images;


+ (instancetype)modelWithTitle:(NSString *)title desc:(NSString *)desc type:(GCAppealCellType)type;

@end

NS_ASSUME_NONNULL_END
