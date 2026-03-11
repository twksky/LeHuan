//
//  GCFamilyDetailMemCell.m
//  AFBrowser
//
//  Created by Yufei on 2022/2/10.
//

#import "QX9_GCFamilyDetailMemCell_MY7.h"
#import "QX9_GCFamilyDetailMemItemView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
#import <GCPublic/GCFamilyDetailModel.h>

@interface QX9_GCFamilyDetailMemCell_MY7 ()

//数据
@property (nonatomic, strong) GCFamilyDetailModel * data;

@end


@implementation QX9_GCFamilyDetailMemCell_MY7

- (void)setCellData:(GCFamilyDetailModel *)data {
    self.data = data;
    CGFloat horItemNum = 5;
    CGFloat itemW = [QX9_GCFamilyDetailMemItemView_MY7 itemViewWidth];
    CGFloat edgeSpace = 16;
    CGFloat itemSpace = floor(Screen_W - 2*edgeSpace - itemW*horItemNum)/(horItemNum - 1);
    
    [self.contentView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    if (data.members.count) {
        
        QX9_GCFamilyDetailMemItemView_MY7 * previousItemV = nil;
        
        NSInteger i = 0;
        for (GCFamilyMemberModel * member in data.members) {
            QX9_GCFamilyDetailMemItemView_MY7 * itemV = [QX9_GCFamilyDetailMemItemView_MY7 new];
            itemV.tag = i;
            [itemV addTarget:self action:@selector(itemClickAction:) forControlEvents:UIControlEventTouchUpInside];
            [itemV setMemberInfo:member];
            [self.contentView addSubview:itemV];
            [itemV mas_makeConstraints:^(MASConstraintMaker *make) {
                if (!previousItemV) {
                    make.left.offset(edgeSpace);
                } else {
                    make.left.equalTo(previousItemV.mas_right).offset(itemSpace);
                }
                make.top.offset(10);
                make.bottom.offset(-10);
            }];
            previousItemV = itemV;
            i ++;
        }
    }
    
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
   
    }
    return self;
}

#pragma mark- Event
- (void)itemClickAction:(QX9_GCFamilyDetailMemItemView_MY7 *)sender {
    NSInteger index = sender.tag;
    !self.itemClickBlk?:self.itemClickBlk(self.data.members[index]);
}
#pragma mark- Getting


@end
