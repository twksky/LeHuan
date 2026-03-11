//
//  GCEditInfoCellFactory.m
//  GCMine
//
//  Created by pst on 2022/1/28.
//

#import "QX9_GCEditInfoCellFactory_MY7.h"
#import "QX9_GCEditInfoCommonTableViewCell_MY7.h"
#import "QX9_GCEditInfoHeaderTableViewCell_MY7.h"
#import "QX9_GCEditInfoVoiceSignTableViewCell_MY7.h"
#import "QX9_GCEditInfoMaterialTableViewCell_MY7.h"
#import "QX9_GCEditInfoIntroduceTableViewCell_MY7.h"
#import "QX9_GCEditInfoLabelTableViewCell_MY7.h"
#import "QX9_GCEditInfoSignTableViewCell_MY7.h"

@implementation QX9_GCEditInfoCellFactory_MY7

+(QX9_GCEditInfoBaseTableViewCell_MY7 *)tableView:(UITableView *)tableView itemModel:(QX9_GCEditInfoItemModel_MY7 *)itemModel{
    NSString *identifier = NSStringFromClass(QX9_GCEditInfoCommonTableViewCell_MY7.class);
    switch (itemModel.itemType) {
            // 头像cell
        case GCEditInfoItemTypeHeaderImage:
        {
            identifier = NSStringFromClass(QX9_GCEditInfoHeaderTableViewCell_MY7.class);
        }
            break;
            // 语音签名
        case GCEditInfoItemTypeVoiceSign:
        {
            identifier = NSStringFromClass(QX9_GCEditInfoVoiceSignTableViewCell_MY7.class);
        }
            break;
            // 个性签名
        case GCEditInfoItemTypeSign:
        {
            identifier = NSStringFromClass(QX9_GCEditInfoSignTableViewCell_MY7.class);
        }
            break;
            // 基础资料，更多资料
        case GCEditInfoItemTypeBaseInfo:
        case GCEditInfoItemTypeMoreInfo:
        {
            identifier = NSStringFromClass(QX9_GCEditInfoMaterialTableViewCell_MY7.class);
        }
            break;
            // 自我介绍
        case GCEditInfoItemTypeIntroduce:
        {
            identifier = NSStringFromClass(QX9_GCEditInfoIntroduceTableViewCell_MY7.class);
        }
            break;
            // 我的标签
        case GCEditInfoItemTypeLabel:
        {
            identifier = NSStringFromClass(QX9_GCEditInfoLabelTableViewCell_MY7.class);
        }
            break;
            // 基础的cell
        default:
        {
            identifier = NSStringFromClass(QX9_GCEditInfoCommonTableViewCell_MY7.class);
        }
            break;
    }
    QX9_GCEditInfoBaseTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    if (!cell) {
        cell = [[NSClassFromString(identifier) alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:identifier];
        
        
    }
    return cell;
}

@end
