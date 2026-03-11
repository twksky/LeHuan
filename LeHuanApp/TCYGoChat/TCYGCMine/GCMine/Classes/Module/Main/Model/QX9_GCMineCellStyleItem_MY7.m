//
//  QX9_GCMineCellStyleItem_MY7.m
//  GCMine
//
//  Created by Apple on 2023/11/1.
//

#import "QX9_GCMineCellStyleItem_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCMineCellStyleItem_MY7


- (CGFloat)userInfoCellH
{
    CGFloat topOffsetY = 25 + StatusBar_H;
    CGFloat titleH = 20;
    CGFloat title_img_y = 15;
    CGFloat imgH = 66;
    CGFloat imgBottomOffsetY = 20;
    CGFloat containerViewH = topOffsetY + titleH+ title_img_y + imgH +imgBottomOffsetY;
    return containerViewH;
}

- (CGFloat)numbersViewH
{
    CGFloat topY = 10;
    CGFloat itemH = 35;
    CGFloat bottomY = 10;
    CGFloat containerH = topY + itemH + bottomY;
    return containerH;
}

- (CGFloat)rechargeShareH
{
    CGFloat topY = 10;
    CGFloat titleH = 58;
    if(Screen_W == 320){
        titleH = 50;
    }
    
    return topY + titleH;
}

- (CGFloat)firstOpH
{
    CGFloat topY = 10;
    CGFloat img_topY = 20;
    CGFloat itemH = 40;
    CGFloat titleH = 14;
    CGFloat title_bottomY = 20;
    
    CGFloat containerH = img_topY + itemH + titleH+title_bottomY;
    
    CGFloat height = topY + containerH;
    return height;
}

- (CGFloat)cellHeight
{
    CGFloat height = 0;
    switch(self.style){
        case GCMineCellStyle_UserInfo:
        {
            height = [self userInfoCellH];
        }
            break;
        case GCMineCellStyle_Numbers:
        {
            height = [self numbersViewH];
        }
            break;
        case GCMineCellStyle_Vip:
        {
            height = 70 ;
        }
            break;
        case GCMineCellStyle_RechareShare:
        {
            height = [self rechargeShareH];
        }
            break;
        case GCMineCellStyle_FirstOperaion:
        {
            height = [self firstOpH];
        }
            
            break;
        case GCMineCellStyle_Banner:
        {
            height = 100;
        }
            break;
        case GCMineCellStyle_Sign:
        {
            height = 48;
        }
            break;
        case GCMineCellStyle_SecondOperation:{
            height = 48;
        }
            break;
        default:
            break;
    }
    
    return  self.hiddenCell? 0 : height;
}

@end
