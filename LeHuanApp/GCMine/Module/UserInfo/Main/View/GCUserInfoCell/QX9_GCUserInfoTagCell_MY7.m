//
//  GCUserInfoTagCell.m
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//

#import "QX9_GCUserInfoTagCell_MY7.h"
#import "TagListView.h"
#import "GCPublic.h"

@interface QX9_GCUserInfoTagCell_MY7 ()

//数据
@property (nonatomic, strong) id  data;


/// 标签视图
@property (nonatomic, strong) TagListView * tagV;

@end


@implementation QX9_GCUserInfoTagCell_MY7

/// 设置数据
/// @param userInfo 数据
- (void)setCellData:(TAUserModel *)userInfo title:(NSString *)title {
    self.titleLab.text = title;
    
    NSMutableArray * tagsArr = [NSMutableArray arrayWithArray:[userInfo.label componentsSeparatedByString:@","]];

    NSMutableArray * showArr = [NSMutableArray array];
    for (NSString * str in tagsArr) {
        TagItemModel * item = [[TagItemModel alloc] initWithStr:str];
        item.fontColor = GCColor_Text1;
        item.bgColor = GCColor_Background;
        [showArr addObject:item];
    }
    
    [self.tagV setTagWithTagArray:showArr];
    
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self setupView];
    }
    return self;
}

//布局
- (void)setupView {
    [self.cornerView addSubview:self.tagV];
    [self.tagV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.cornerView.mas_top).offset(12);
        make.left.right.offset(0);
        make.bottom.offset(-20);
    }];

}

#pragma mark- Getting
- (TagListView *)tagV {
    if (!_tagV) {
        _tagV = [[TagListView alloc]initWithFrame:CGRectMake(0, 80, Screen_W-16*2, 0)];
//        _tagV.backgroundColor = [UIColor lightGrayColor];
        _tagV.canTouch = NO;
        _tagV.signalTagColor=[UIColor whiteColor];

        _tagV.limitNum = 0;
        _tagV.edgeInset = UIEdgeInsetsMake(0, 16, 0, 16);
        
        _tagV.labHorMargin = 6;
        _tagV.labVerMargin = 6;
        
        _tagV.horPadding = 14;
        _tagV.verPadding = 8;
        _tagV.fontColor = Color(@"#575757");
        
        
        _tagV.itemCornerRadio = 14;
        _tagV.itemFont = Fnt(11);
        
    }
    return _tagV;
}

@end
