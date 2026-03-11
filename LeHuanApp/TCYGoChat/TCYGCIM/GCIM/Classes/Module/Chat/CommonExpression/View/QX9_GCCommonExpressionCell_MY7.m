//
//  GCCommonExpressionCell.m
//  GCIM
//
//  Created by xqh on 2022/2/12.
//

#import "QX9_GCCommonExpressionCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

@interface QX9_GCCommonExpressionCell_MY7 ()

@property (nonatomic, strong) NSIndexPath *indexP;
@property (nonatomic, strong) UILabel *detailLab;
@property (nonatomic, strong) UILabel *statusLab;

@end

@implementation QX9_GCCommonExpressionCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    
    self.detailLab = UILabel.new;
    self.detailLab.tag = 111;
    self.detailLab.font = GCFont_Regular(16);
    self.detailLab.textColor = GCColor_Text1;
    self.detailLab.numberOfLines = 0;
    
    [self.contentView addSubview:self.detailLab];
    [self.detailLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-86);
        make.left.offset(26);
        make.top.offset(14);
        make.bottom.offset(-14);
    }];
    
    self.statusLab = UILabel.new;
    self.statusLab.tag = 112;
    self.statusLab.font = GCFont_Regular(14);
    self.statusLab.textColor = GCColor_Red;
    self.statusLab.text = @"审核中";
    [self.contentView addSubview:self.statusLab];
    [self.statusLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.left.equalTo(self.detailLab.mas_right).offset(10);
        make.centerY.offset(0);
    }];
//    self.statusLab.hidden = YES;
    // 抗压缩
    [self.statusLab setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    
    UIView *line = [UIView new];
    line.backgroundColor = [GCColorFromString(@"#0C101B") colorWithAlphaComponent:.05];
    [self.contentView addSubview:line];
    [line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-26);
        make.left.offset(26);
        make.height.mas_equalTo(.5);
        make.bottom.offset(0);
    }];

    
    
}

- (void)updateWithContent:(NSString *)content indexPath:(NSIndexPath *)indexPath isReview:(BOOL)isReview {
    _indexP = indexPath;
    self.detailLab.text = content;
    self.statusLab.hidden = !isReview;
    self.rightButtons = [self createRightButtons:nil];
}

#pragma mark - 侧滑
- (NSArray *)createRightButtons:(BOOL)onlyDelete {
    NSMutableArray * result = [NSMutableArray new];
    NSMutableArray * titles = [NSMutableArray new];
    [titles addObject:@"删除"];
    NSMutableArray <UIColor *>* colors = [NSMutableArray arrayWithArray:@[GCColor_Red]];
    NSArray <NSNumber *> *widths = @[@(70), @(70), @(70)];

    WeakSelf(self);
    for (int i = 0; i < titles.count; i++) {
        MGSwipeButton * button = [MGSwipeButton buttonWithTitle:titles[i] icon:nil backgroundColor:colors[i] padding:0 callback:^BOOL(MGSwipeTableCell * sender) {
            NSString * title = titles[i];
            if ([title isEqualToString:@"删除"]) {
                if ([weakself.delegate respondsToSelector:@selector(commonExpressionCell:deleteActionAtIndexPath:)]) {
                    [weakself.delegate commonExpressionCell:weakself deleteActionAtIndexPath:weakself.indexP];
                }
                return NO;
            }
            return YES;
                                                       
        }];
        button.titleLabel.font = GCFont_Regular(16);
        button.buttonWidth = [widths[i] floatValue];
        CGRect rect = button.frame;
        rect.size.width = [widths[i] floatValue];
        button.frame = rect;
        [result addObject:button];
    }
    
    return result;
}

@end
