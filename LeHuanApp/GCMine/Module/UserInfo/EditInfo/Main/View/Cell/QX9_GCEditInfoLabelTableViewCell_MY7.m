//
//  GCEditInfoLabelTableViewCell.m
//  GCMine
//
//  Created by pst on 2022/1/28.
//
//  我的标签cell
#import "QX9_GCEditInfoLabelTableViewCell_MY7.h"
#import "TagListView.h"

@interface QX9_GCEditInfoLabelTableViewCell_MY7 ()
/** 标签 */
@property (nonatomic, strong) UILabel *tagLab;
/// 标签视图
@property (nonatomic, strong) TagListView * tagV;
@end

@implementation QX9_GCEditInfoLabelTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
    }
    return self;
}

#pragma mark -- UI



- (void)configSubviews
{
    UIView *cornerView = self.cornerView;
    GCViewRadius(cornerView, 6);
   // CGFloat lineOffsetX = 10;
    CGFloat cornerOffsetX = 10;
    
    
    // 主标题
    self.mainLab.font = Fnt(16);
    [self.mainLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(16);
        make.left.offset(16);
        make.height.mas_equalTo(20);
        make.width.mas_lessThanOrEqualTo(100);
    }];
    
    [self.contentView addSubview:self.lineImgV];
    [self.contentView sendSubviewToBack:self.lineImgV];
    [self.lineImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.mainLab.mas_bottom);
        make.centerX.equalTo(self.mainLab.mas_centerX);
        make.width.equalTo(@(68));
        make.height.equalTo(@(5));
    }];
    [self.contentView addSubview:self.awardLab];
    
    self.awardLab.backgroundColor = [UIColor clearColor];
    self.awardLab.layer.borderColor = Color(@"#9F3AFF").CGColor;
    self.awardLab.layer.borderWidth = 1.0f;
    GCViewRadius(self.awardLab, 10);
    // 奖励
    [self.awardLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.mainLab.mas_right).mas_offset(10);
       // make.right.offset(-16);
        make.height.mas_equalTo(20);
        make.centerY.mas_equalTo(self.mainLab.mas_centerY);
        make.height.mas_greaterThanOrEqualTo(@(40));
        make.right.mas_lessThanOrEqualTo(-(104 + 4));
    }];
    
    
    [cornerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.mainLab.mas_bottom).offset(5);
        make.left.offset(cornerOffsetX);
        make.right.offset(-cornerOffsetX);
        make.bottom.offset(0);
    }];
    
    // 副标题
    [self.subLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-40);
        make.height.mas_equalTo(40);
        make.top.offset(0);
       // make.centerY.equalTo(.mas_centerY);
    }];
    
    // 箭头
    [self.arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-16);
        make.centerY.equalTo(self.subLab.mas_centerY);
        make.width.height.mas_equalTo(22);
    }];
    
    [cornerView addSubview:self.placeLb];
    
    [self.placeLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(10);
        make.centerY.equalTo(self.subLab.mas_centerY);
    }];
    
    self.placeLb.text = @"添加标签让对方更快了解你~";
    
    
    
}

#pragma mark -- 数据
-(void)setItemModel:(QX9_GCEditInfoItemModel_MY7 *)itemModel{
    [super setItemModel:itemModel];
    
    if (!itemModel.isUnFinish) {
        
        NSMutableArray * tagsArr = [NSMutableArray arrayWithArray:[itemModel.desc componentsSeparatedByString:@","]];
        NSMutableArray * showArr = [NSMutableArray array];
        for (NSString * str in tagsArr) {
            TagItemModel * item = [[TagItemModel alloc] initWithStr:str];
            item.fontColor = GCColor_Text1;
            item.bgColor = GCColor_Background;
            [showArr addObject:item];
        }
        
        [self.tagV setTagWithTagArray:showArr];
        
        // 标签列表
        self.tagV.hidden = NO;
//        [self.tagV mas_remakeConstraints:^(MASConstraintMaker *make) {
//            make.top.equalTo(self.mainLab.mas_bottom).offset(12);
//            make.left.offset(0);
//            make.width.mas_equalTo(Screen_W);
//            make.bottom.offset(-16);
//        }];
        
        // 标签
        [self.tagLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(0);
        }];
        
    }
    // 未完善
    else{
        self.tagLab.textColor = GCColor_Text4;
        self.tagLab.text = itemModel.desc;
        // 标签
        [self.tagLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(self.mainLab.mas_bottom).mas_offset(40);
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.height.mas_greaterThanOrEqualTo(14);
            make.bottom.mas_equalTo(-16);
        }];
        
        // 标签列表
        self.tagV.hidden = YES;

    }
}
/** tagLab */
-(UILabel *)tagLab{
    if (!_tagLab) {
        _tagLab = [UILabel new];
        _tagLab.textColor = GCColor_Text4;
        _tagLab.font = Fnt(12);
        _tagLab.numberOfLines = 0;
        [self.contentView addSubview:_tagLab];
    }
    return _tagLab;
}
#pragma mark- Getting
- (TagListView *)tagV {
    if (!_tagV) {
        
        CGFloat offsetX = 10;
        CGFloat containerW = Screen_W - offsetX*2;
        
        
        _tagV = [[TagListView alloc]initWithFrame:CGRectMake(offsetX, 80, containerW, 0)];
//        _tagV.backgroundColor = [UIColor lightGrayColor];
        _tagV.canTouch = NO;
        _tagV.signalTagColor=[UIColor whiteColor];

        _tagV.limitNum = 0;
        _tagV.edgeInset = UIEdgeInsetsMake(0, 16, 0, 16);
        
        _tagV.labHorMargin = 6;
        _tagV.labVerMargin = 6;
        
        _tagV.horPadding = 14;
        _tagV.verPadding = 8;
        
        _tagV.itemCornerRadio = 6;
        _tagV.itemFont = Fnt(12);
        [self.contentView addSubview:self.tagV];
        [_tagV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.mainLab.mas_bottom).offset(40);
            make.left.offset(offsetX);
            make.width.mas_equalTo(containerW);
            make.bottom.offset(-16);
        }];

    }
    return _tagV;
}
@end
