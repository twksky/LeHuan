//
//  GCFamilyDetailAudioRoomCell.m
//  GCIM
//
//  Created by xqh on 2022/4/26.
//

#import "QX9_GCFamilyDetailAudioRoomCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCRoomModuleService.h>

@implementation QX9_GCFamilyDetailAudioRoomCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
   
    }
    return self;
}

- (void)configSubviews {
    self.roomList = [GCRoomModuleService getFamilyDetailRoomListView];
    [self.contentView addSubview:self.roomList];
    
    [self.roomList mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.left.right.offset(0);
        make.bottom.offset(0);
    }];
}

- (void)attachData:(NSArray *)dataArray {
    if ([self.roomList respondsToSelector:@selector(setDataSource:)]) {
        [self.roomList performSelector:@selector(setDataSource:) withObject:dataArray];
    }
}

@end
