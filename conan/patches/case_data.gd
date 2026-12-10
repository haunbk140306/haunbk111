class_name CaseData
extends RefCounted

const CLUES := {
	"appointment": ["Cuộc hẹn lúc 21:02", "Điện thoại gốc của Takeda: ‘Tôi đến lối sau nhà ga rồi. Tôi mang túi nâu.’ Mizuno trả lời: ‘Đợi tôi một chút.’ Tin nhắn xác nhận cuộc hẹn, chưa chứng minh ai gây án."],
	"original": ["47 giây bị cắt", "Bản gốc tại tiệm Aoki: Sasaki hỏi địa chỉ, được Takeda chỉ sang tòa bên cạnh rồi rời đi. Sau đó Takeda đợi một người mặc áo khoác tối màu. Góc khuất vụ án không nằm trong tầm camera."],
	"alibis": ["Hai ngoại phạm độc lập", "Cảnh sát đối chiếu: Sasaki xuất hiện liên tục ở quầy cửa hàng 21:03–21:09. Aoki xuất hiện liên tục ở quầy tiệm ảnh trong cùng thời gian. Bóng đen vào ngõ lúc 21:04, chạy ra lúc 21:07."],
	"screenshot": ["Lời hủy hẹn chưa được xác thực", "Mizuno đưa ảnh chụp tin nhắn ‘Tôi bận, không đến được’. Trên cuộc trò chuyện gốc trong điện thoại Takeda không có tin này. Đây là mâu thuẫn cần điều tra, không tự động chứng minh ảnh giả."],
	"route": ["Đường chạy và chiếc túi", "Hai camera được đồng bộ bằng xe vệ sinh chạy qua liên tiếp. Bóng đen mang túi nâu vào nhà xe. Mizuno bước ra sau đó, không áo khoác và không túi. Bản ghi liên tục không có người khác vào hoặc ra."],
	"exit": ["Nhà xe chỉ có một lối sử dụng", "Cảnh sát kiểm tra cửa sau: niêm phong cũ còn nguyên. Cửa sổ có song cố định. Bản ghi từ trước khi bóng đen vào cho thấy nhà xe không có người; không ai khác đi qua cửa."],
	"bag": ["Vật chứng trong tủ nhà xe", "Túi nâu được xác nhận thuộc về Takeda, áo khoác tối màu và tài liệu điều tra được tìm thấy trong tủ cuối nhà xe. Tài liệu nêu Mizuno phụ trách nội dung cho tài khoản từ thiện giả. Động cơ giải thích hành vi; camera và vật chứng xác định hành trình."]
}
const QUIZZES := {
	"video": {
		"question": "Một clip học sinh cãi nhau bị cắt ngắn, có nhiều lượt chia sẻ, đã đủ để kết luận bạn ấy bắt nạt người khác.",
		"answer": false,
		"explain": "Lượt chia sẻ không chứng minh nội dung đúng. Cần xem bản đầy đủ, kiểm tra ngữ cảnh và nhờ giáo viên hỗ trợ thay vì vội kết tội."
	},
	"screen": {
		"question": "Người tự xưng là nhân viên hỗ trợ học bổng có thể yêu cầu em gửi mã OTP để nhận tiền.",
		"answer": false,
		"explain": "Không chia sẻ OTP, mật khẩu hoặc mã xác thực. Xác nhận thông tin học bổng qua trường hay đơn vị tổ chức chính thức."
	},
	"final": {
		"question": "Khi được phép dùng AI hỗ trợ học tập, em vẫn cần kiểm tra thông tin, tự hiểu bài và thực hiện phần việc giáo viên yêu cầu tự làm.",
		"answer": true,
		"explain": "AI có thể trả lời sai hoặc tạo nguồn không tồn tại. Dùng AI đúng quy định, kiểm chứng kết quả và trung thực về phần hỗ trợ."
	}
}
const OBJECTS := [
	{"id":"mori", "title":"Mori Kogoro", "pos":Vector2(480,288)},
	{"id":"phone", "title":"Vị trí điện thoại rơi", "pos":Vector2(1432,584)},
	{"id":"camera", "title":"Tiệm ảnh Aoki · Camera gốc", "pos":Vector2(1302,285)},
	{"id":"store", "title":"Cửa hàng · Kiểm tra ngoại phạm", "pos":Vector2(226,657)},
	{"id":"mizuno", "title":"Mizuno Ren · Cộng tác viên", "pos":Vector2(922,658)},
	{"id":"route", "title":"Camera đầu ngõ · Đường chạy", "pos":Vector2(1457,658)},
	{"id":"exit", "title":"Lối sau nhà xe · Niêm phong", "pos":Vector2(1508,847)},
	{"id":"garage", "title":"Nhà xe · Kiểm tra tủ", "pos":Vector2(1385,994)},
	{"id":"board", "title":"Mori · Bảng suy luận", "pos":Vector2(864,742)}
]
const GOALS := [
	["Nhận hồ sơ vụ án", "Gặp Mori trước quán cà phê, phía tây bắc.", "mori"],
	["Tiếng rung dưới tán cây", "Kiểm tra vị trí điện thoại rơi ở ngõ sau nhà ga.", "phone"],
	["Đoạn phim kết thúc quá sớm", "Tìm bản camera gốc tại tiệm ảnh Aoki.", "camera"],
	["Kiểm tra lời buộc tội", "Đối chiếu ngoại phạm tại cửa hàng tiện lợi.", "store"],
	["Người có cuộc hẹn", "Kiểm tra lời khai và ảnh tin nhắn của Mizuno.", "mizuno"],
	["Lần theo chiếc túi nâu", "Đối chiếu camera đầu ngõ bằng một sự kiện chung.", "route"],
	["Có lối ra nào khác?", "Kiểm tra phía sau nhà xe ở khu phố cũ.", "exit"],
	["Tìm vật chứng bị giấu", "Vào nhà xe và kiểm tra dãy tủ cuối phòng.", "garage"],
	["Ghép lại sự thật", "Trở lại bảng suy luận cùng Mori.", "board"],
	["Đừng để tin giả tiếp tục lan", "Đính chính bằng nguồn xác nhận và bảo vệ riêng tư.", "board"]
]
