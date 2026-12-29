// Mazda OTA — our own over-the-air update module.
//
// This replaces the vendor's cloud module. The vendor version talked to Alibaba
// Cloud (Aliyun OSS): it checked for firmware there and, from the settings page's
// "problem report" form, uploaded the device logs and whatever you typed to the
// vendor's bucket using an access key baked into the firmware.
//
// This version points nowhere outside the dongle. The update check reads a local
// manifest (lan/mzota.json) served by the dongle itself, so by default it always
// reports "up to date" and contacts no outside server. The log/report upload is
// removed. To use our own update server later, set MAZDA_OTA_BASE to its URL and
// host a manifest + image there; the rest of the flow (download, then hand off to
// the dongle's own /cgi-bin/index.cgi?id=upload) is unchanged.

// Where Mazda OTA looks for updates. Empty = the dongle's own local manifest only.
var MAZDA_OTA_BASE = "";

var cpbox_dir = "";
var cpbox_retry = 0;
var txt;
var timer_count = 29;

function set_percent(v) {
	var s = (0 | v) + "%";
	var d = document.getElementById("fw_prog");
	d.style.width = s;
	d = document.getElementById("txt11");
	d.innerText = s;
}

async function download_fw(url) {
	var response = await fetch(url);
	var reader = response.body.getReader();
	var contentLength = +response.headers.get('Content-Length');
	var receivedLength = 0;
	var chunks = [];
	if (response.status != 200) {
		return '';
	}
	set_percent(0);
	console.log("start download");
	while (true) {
		var { done, value } = await reader.read();
		if (done) break;
		if (!tfw) throw 'offline';
		chunks.push(value);
		receivedLength += value.length;
		var p = receivedLength * 50 / contentLength;
		set_percent(p);
		console.log("download " + p * 2 + "%");
	}
	var chunksAll = new Uint8Array(receivedLength);
	var position = 0;
	for (var chunk of chunks) {
		chunksAll.set(chunk, position);
		position += chunk.length;
	}
	set_percent(50);
	console.log("download complete");
	return chunksAll;
}

function show_progress(show) {
	var bd = document.getElementById("fw_prog_bd");
	if (bd) {
		bd.style.display = show ? "inline" : "none";
	}
}

function show_fwbtn(show) {
	var d = document.getElementById("txt12");
	if (d) {
		if (show) {
			d.className = d.className.slice(0, -18);
			d.href = "javascript:onUpdate();";
		} else {
			d.className += " weui-btn_disabled";
			d.href = "javascript:;";
		}
	}
}

function show_logbtn(show) {
	var d = document.getElementById("txt9");
	if (d) {
		if (show) {
			d.className = d.className.slice(0, -18);
			d.href = "javascript:onCommit();";
		} else {
			d.className += " weui-btn_disabled";
			d.href = "javascript:;";
		}
	}
}

var timer_8min = function () {
	if (timer_count < 0) {
		return;
	}
	set_percent(100 - timer_count / 4);
	if (timer_count > 0) {
		fetch("/cgi-bin/index.cgi?id=host").then(r => r.json()).then(j => {
			if (j.update == null) {
				timer_count--;
			} else if (j.update == 3) {
				timer_count = 0;
			} else if (j.update > 3) {
				if (cpbox_retry > 0) {
					var d = document.getElementById("txt11");
					if (d) { d.innerText = "fail: " + j.update; }
					show_fwbtn(true);
					show_progress(false);
					timer_count = -1;
				} else if (cpbox_retry > 0) {
					cpbox_retry++;
				}
				timer_count--;
			}
			window.setTimeout(timer_8min, 4000);
		});
	} else {
		var d = document.getElementById("txt11");
		d.innerText = txt[3];
		show_progress(false);
	}
}

function upload_fw(blob) {
	var xhr = new XMLHttpRequest();
	var fd = new FormData();
	console.log("type = " + typeof (blob));
	fd.append("file", new Blob([blob]));
	xhr.onreadystatechange = function () {
		if (xhr.readyState == 4) {
			var d = document.getElementById("txt11");
			if (xhr.status === 200) {
				if (d) { d.innerText = txt[5]; }
				console.log(xhr.responseText);
				cpbox_retry = 0;
				timer_count = 119;
				timer_8min();
			} else {
				if (d) { d.innerText = txt[6]; }
				console.log(xhr.status);
				show_fwbtn(true);
				show_progress(false);
			}
		}
	};
	xhr.upload.addEventListener("progress", function (e) {
		var p = (e.loaded / e.total) * 20;
		set_percent(50 + p);
		console.log("upload " + p * 2 + "%");
	}, false);
	xhr.upload.addEventListener('loadstart', function (e) {
		console.log("start upload");
	});
	xhr.open("POST", "/cgi-bin/index.cgi?id=upload");
	xhr.send(fd);
}

var tfw = false;
var ifw = null;

function ontfw(r) {
	if (tfw && r.status == 200) {
		timer_count = Date.now();
		setTimeout(function () {
			fetch("/cgi-bin/index.cgi?id=host").then(r => ontfw(r)).catch(e => console.log(e));
		}, 1000);
	}
}

function update_fw(url) {
	show_fwbtn(false);
	ifw = setTimeout(function () {
		var d = document.getElementById("txt11");
		if (d) { d.innerText = "fail: offline"; }
		window.location.reload();
	}, 2000);
	fetch("/cgi-bin/index.cgi?id=host").then(r => {
		if (r.status == 200) {
			clearTimeout(ifw);
			show_progress(true);
			timer_count = Date.now();
			tfw = true;
			fetch("/cgi-bin/index.cgi?id=host").then(r => ontfw(r)).catch(e => console.log(e));
			ifw = setInterval(function () {
				var t = Date.now();
				if (timer_count + 3000 < t) {
					tfw = false;
					window.location.reload();
				}
			}, 1000);
			download_fw(url).then(blob => {
				tfw = false;
				clearInterval(ifw);
				upload_fw(blob);
			}).catch(err => {
				var d = document.getElementById("txt11");
				if (d) { d.innerText = "fail: " + err; }
				show_fwbtn(true);
				show_progress(false);
			});
			console.log("start update_fw");
		}
	});
}

// The vendor's "problem report" form uploaded device logs and the form contents
// to its cloud. Mazda OTA sends nothing: the form stays usable but does not leave
// the dongle.
function update_log(j) {
	console.log("Mazda OTA: reporting is off; nothing was uploaded.", j);
	show_logbtn(true);
}

function cpbox_init(j) {
	var v = j.sys.appver.split('.');
	cpbox_dir = '/' + v[1];
	txt = j.res.val;
}

// The update manifest. By default a local file on the dongle, so nothing is sent
// outside. Point MAZDA_OTA_BASE at our own server to enable real updates.
function cpbox_geturl() {
	return MAZDA_OTA_BASE + "/lan/mzota.json";
}

function findVer() {
	return txt[2];
}

function lastedVer() {
	return txt[3];
}

// Vendor Android-Auto certificate refresh fetched a file from the Alibaba bucket.
// We are CarPlay-only here, so Mazda OTA does nothing.
function aa_update() {
	console.log("Mazda OTA: certificate refresh is off.");
}
