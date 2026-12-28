"""Prepare the fruit stall references. Inspect them before street_multiview.py fruit_stall."""
from street_views import D, draw
from street_multiview import views

DESCRIPTION = (
    "中国县城夜市水果摊，宽209深126高229厘米。红白相间的帆布平顶篷，前沿短垂边，"
    "四根炭黑色方钢柱。敞开式售卖窗口，顶部下方保留悬挂招牌的空隙，不画招牌。"
    "腰高木柜，正面蜂蜜棕色横木板，背面两扇带金属拉手的柜门。"
    "台面三只浅木条周转筐向顾客微倾，正视图从左到右分别为鲜橘、青梨、红苹果，"
    "果实饱满层叠，有自然色差，零星绿叶。哑光织物、木纹、细微使用痕迹。"
    "没有人、车轮、文字、价签、附属物或背景。"
)

if __name__ == "__main__":
    D.mkdir(exist_ok=True, parents=True)
    if not (D / "fruit_stall.png").exists():
        draw(("fruit_stall", DESCRIPTION))
    if not (D / "fruit_stall.png").exists():
        raise SystemExit("No reference sheet. Check the image job before retrying.")
    views("fruit_stall")
