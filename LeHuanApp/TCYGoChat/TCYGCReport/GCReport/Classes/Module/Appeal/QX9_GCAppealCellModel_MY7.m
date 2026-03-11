//
//  GCAppealCellModel.m
//  GCReport
//
//  Created by xqh on 2022/3/7.
//

#import "QX9_GCAppealCellModel_MY7.h"

@implementation QX9_GCAppealCellModel_MY7



+ (instancetype)modelWithTitle:(NSString *)title desc:(NSString *)desc type:(GCAppealCellType)type {
    QX9_GCAppealCellModel_MY7 *model = QX9_GCAppealCellModel_MY7.new;
    model.title = title;
    model.desc = desc;
    model.type = type;
    model.images = @[@"",@"",@""].mutableCopy;
    return model;
}
@end
