//
//  GCVipPrivilegeModel.m
//  GCMine
//
//  Created by Apple on 2023/4/7.
//

#import "QX9_GCVipPrivilegeModel_MY7.h"

@implementation QX9_GCVipPrivilegeModel_MY7



- (NSString *)getTitle
{
    if(_name || _name.length > 0) return _name;
    
    NSString *title = nil;
    
    switch(_type) {
        case GCVipPrivilegeTypeChat:
            title = @"聊天5折";
            break;
        case GCVipPrivilegeTypeVideo:
            title = @"视频8折";
            break;
        case GCVipPrivilegeTypeDaShan:
            title = @"免费搭讪";
            break;
        case GCVipPrivilegeTypeVisitHistory:
            title = @"访客记录";
            break;
        case GCVipPrivilegeTypeRecommend:
            title = @"优先推荐";
            break;
        case GCVipPrivilegeTypeHotMoment:
            title = @"热门动态";
            break;
        case GCVipPrivilegeTypeSpecialColor:
            title = @"昵称变色";
            break;
        case GCVipPrivilegeTypeSpecialTag:
            title = @"专属标识";
            break;
        default:
            title = @"";
            break;
    }
    
    _name = title;
    
    return _name;
}

- (NSString *)getDes
{
    if(_subName || _subName.length > 0) return _subName;
    
    NSString *des = nil;
    
    switch(_type) {
        case GCVipPrivilegeTypeChat:
            des = @"每日领取30次聊天5折机会";
            break;
        case GCVipPrivilegeTypeVideo:
            des = @"每日领取1次视频8折机会";
            break;
        case GCVipPrivilegeTypeDaShan:
            des = @"搭讪全部免费,多搭讪早日脱单";
            break;
        case GCVipPrivilegeTypeVisitHistory:
            des = @"看看谁关注我,更容易走到一起";
            break;
        case GCVipPrivilegeTypeRecommend:
            des = @"让你快人一步遇到有缘人";
            break;
        case GCVipPrivilegeTypeHotMoment:
            des = @"动态更容易上热门，背更多人看到";
            break;
        case GCVipPrivilegeTypeSpecialColor:
            des = @"昵称变色更显眼，获得更多人关注";
            break;
        case GCVipPrivilegeTypeSpecialTag:
            des = @"至尊VIP专属标识，VIP专属认证";
            break;
        default:
            des = @"";
            break;
    }
    
    _subName = des;
    
    return _subName;
}


- (NSString *)getIcon
{
    if(_imgIcon || _imgIcon.length >0) return _imgIcon;
    
    
    NSString *icon = nil;
    
    switch(_type) {
        case GCVipPrivilegeTypeChat:
            icon = @"vip_chat";
            break;
        case GCVipPrivilegeTypeVideo:
            icon = @"vip_video_discount";
            break;
        case GCVipPrivilegeTypeDaShan:
            icon = @"vip_dashan";
            break;
        case GCVipPrivilegeTypeVisitHistory:
            icon = @"vip_history";
            break;
        case GCVipPrivilegeTypeRecommend:
            icon = @"vip_recommend";
            break;
        case GCVipPrivilegeTypeHotMoment:
            icon = @"vip_hot_moment";
            break;
        case GCVipPrivilegeTypeSpecialColor:
            icon = @"vip_change_color";
            break;
        case GCVipPrivilegeTypeSpecialTag:
            icon = @"vip_special_tag";
            break;
        default:
            icon = @"";
            break;
    }
    
    _imgIcon = icon;
    
    return icon;
    
}
@end
