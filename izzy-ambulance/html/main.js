var basket = {};
var myInventory = {};
var orderList = {};
var totalPrice = 0;

var targetId = 0;
var billPage = false;
var PlayersPage = false;

var target = {
	player: undefined,
	invoice: undefined,
};

$(function () {
	window.addEventListener('message', function (event) {
		var item = event.data;
		if (item.action == 'dead') {
			$('.pages').hide();
			if (item.value) {
				$('.page-7').show();
				$('body').show();
			} else {
				$('body').hide();
			}
		}
		if (item.action == 'closemenuall') {
			$('.medic-call-name-inp').val('');
			$('.call-reason-content-text').val('');

			$('.pages').hide();
			$('body').hide();

			$('.home-page-content-2').hide();
			$('.home-page-content-1').hide();
			$('.main-container').hide();

			$('.delete').remove();

			back();

			target = {
				player: undefined,
				invoice: undefined,
			};
		}
		if (item.action == 'updateBone') {
			$('.' + item.id).text(item.value + '%');

			if (item.value > 90) {
				$('.main-' + item.id).addClass('active');
			} else {
				$('.main-' + item.id).removeClass('active');
			}
		}
		if (item.action == 'timer') {
			$('.remained-time-main-text').text(formatTime(item.time));
		}
		if (item.action == 'updateName') {
			$('.dead-place-name-text').text(item.name);
		}
		if (item.action == 'call') {
			$('.page-4').show();
			$('body').show();
		}
		if (item.action == 'openMDT') {
			$('.pages').hide();
			$('.page-1').show();

			$('.main-container').show();

			$('.home-page-content-2').hide();
			$('.home-page-content-1').show();

			mainPage();

			$('body').show();
		}
		if (item.action == 'addCall') {
			let text = 'Citizen Call';
			if (item.value.isDead) {
				text = 'Injured Alert';
			}

			// Yeni div elemanı oluştur
			const div = document.createElement('div');
			div.classList.add('home-card', 'delete');

			// İç kısımlar için diğer elementler oluşturuluyor
			const topBox = document.createElement('div');
			topBox.classList.add('home-card-top-box');
			const iconImg = document.createElement('img');
			iconImg.src = 'public/people-icon.svg';
			iconImg.classList.add('citizen-icon');

			const callText = document.createElement('p');
			callText.classList.add('home-card-citizen-call-text');
			callText.textContent = text;

			topBox.appendChild(iconImg);
			topBox.appendChild(callText);
			div.appendChild(topBox);

			const contentText = document.createElement('div');
			contentText.classList.add('home-card-content-text');
			contentText.textContent = item.value.reason;
			div.appendChild(contentText);

			const playerAndLocationContainer = document.createElement('div');
			playerAndLocationContainer.classList.add('home-card-player-and-location-container');

			const playerWrapper = document.createElement('div');
			playerWrapper.classList.add('player-wrapper');
			const playerIcon = document.createElement('img');
			playerIcon.src = 'public/two-human-icon.svg';
			playerIcon.classList.add('player-two-human-icon');
			const playerAmount = document.createElement('p');
			playerAmount.classList.add('home-card-player-amount');
			playerAmount.textContent = `${item.players} Player`;

			playerWrapper.appendChild(playerIcon);
			playerWrapper.appendChild(playerAmount);
			playerAndLocationContainer.appendChild(playerWrapper);

			const locationWrapper = document.createElement('div');
			locationWrapper.classList.add('location-wrapper');
			const locationIcon = document.createElement('img');
			locationIcon.src = 'public/location-icon.svg';
			locationIcon.classList.add('player-two-human-icon');
			const locationText = document.createElement('p');
			locationText.classList.add('home-location-text');
			locationText.textContent = item.value.street;

			locationWrapper.appendChild(locationIcon);
			locationWrapper.appendChild(locationText);
			playerAndLocationContainer.appendChild(locationWrapper);

			const dateWrapper = document.createElement('div');
			dateWrapper.classList.add('date-wrapper');
			const dateIcon = document.createElement('img');
			dateIcon.src = 'public/clock.svg';
			dateIcon.classList.add('player-two-human-icon-sss');
			const dateText = document.createElement('p');
			dateText.classList.add('home-location-text');
			dateText.textContent = item.value.date;

			dateWrapper.appendChild(dateIcon);
			dateWrapper.appendChild(dateText);
			playerAndLocationContainer.appendChild(dateWrapper);

			div.appendChild(playerAndLocationContainer);

			// Accept butonu ekleme
			const acceptButton = document.createElement('div');
			acceptButton.classList.add('home-card-accept-btn');
			acceptButton.textContent = 'Accept';
			acceptButton.onclick = function () {
				details(item.value.name, item.value.id, item.value.reason, item.id);
			};

			div.appendChild(acceptButton);

			document.querySelector('.home-card-container').appendChild(div);
		}
		if (item.action == 'resetCall') {
			$('.home-card').remove();
		}
		if (item.action == 'updateInformation') {
			$('.medicers-amount').text(item.medicers);
			$('.rank-red-text').text(item.rank);
			$('.salary-amount').text(formatBalance(item.salary));
		}
		if (item.action == 'resetInvoices') {
			$('.invoices-item').remove();
			$('.give-select-box-billing').remove();
		}
		if (item.action == 'resetPlayers') {
			$('.give-select-box').remove();
		}
		if (item.action == 'addInvoice') {
			let div =
				`<div class="invoices-item">
			<div class="invoices-left-box">` +
				item.value.name +
				`</div>
			<div class="invoices-cash-text">` +
				formatBalance(item.value.price) +
				`</div>
			<div onclick="removeInvoice('` +
				item.id +
				`')" class="invoices-delete-btn">Delete</div>
			</div>`;

			$('.invoices-item-container').append(div);

			div = `<div onclick="selectInvoice('` + item.id + `', '` + item.value.price + `')" class="give-select-box-billing invoice_` + item.id + `">` + item.value.name + `</div>`;

			$('.give-select-box-container-billing').append(div);

			if (!item.first) {
				$('.invoice_' + item.id).addClass('select-box-none');
			} else {
				target['invoice'] = item.id;
				$('.give-inp').val(formatBalance(parseInt(item.value.price)));
			}
		}
		if (item.action == 'addPlayer') {
			div = `<div onclick="selectPlayer('` + item.id + `')" class="give-select-box players_` + item.id + `">` + item.value.name + `</div>`;

			$('.give-select-box-container').append(div);
			console.log(item.id);
			if (!item.first) {
				$('.players_' + item.id).addClass('select-box-none');
			} else {
				target['player'] = item.id;
			}
		}
		if (item.action == 'addInvoice2') {
			div = `<div onclick="selectInvoice('` + item.id + `', '` + item.value.price + `')" class="give-select-box-billing invoice_` + item.id + `">` + item.value.name + `</div>`;

			$('.give-select-box-container-billing').append(div);

			if (!item.first) {
				$('.invoice_' + item.id).addClass('select-box-none');
			} else {
				$('.give-inp').val(formatBalance(parseInt(item.value.price)));
				target['invoice'] = item.id;
			}
		}
		if (item.action == 'actionMenu') {
			$('.pages').hide();
			$('body').show();
			$('.page-5').show();
		}
		if (item.action == 'medicerMenu') {
			$('.pages').hide();
			$('body').show();
			$('.page-6').show();
		}
		if (event.data.action == 'update') {
			if (event.data.onscreen) {
				$(`.${event.data.bone}_char`).show();
				$(`.${event.data.bone}_char`).css('transform', 'translate(-' + event.data.x + '%, -' + event.data.y + '%');
				$(`.${event.data.bone}_char`).css('top', event.data.y - 8 + '%');
			} else {
				$(`#${event.data.bone}`).hide();
			}
		}
		if (item.action == 'addItems') {
			$('.medic-system-items-container').html('');
			var items = item.value;

			console.log('client data', item);

			items.forEach((element) => {
				let div =
					`<div class="medic-system-item" data-id="` +
					element.id +
					`" draggable="true">
			<div class="medic-system-item-text">` +
					element.value.label +
					`</div>
			<img src="public/items/` +
					element.id +
					`.png" class="medic-system-item-img">
			</div>`;
				$('.medic-system-items-container').append(div);
			});

			// let div =
			// 	`<div class="medic-system-item" data-id="` +
			// 	item.id +
			// 	`" draggable="true">
			// <div class="medic-system-item-text">` +
			// 	item.value.label +
			// 	`</div>
			// <img src="public/items/` +
			// 	item.id +
			// 	`.png" class="medic-system-item-img">
			// </div>`;
			// $('.medic-system-items-container').append(div);

			$('.medic-system-item').draggable({
				helper: 'clone',
				appendTo: 'body',
				revert: 'invalid',
				start: function (event, ui) {
					ui.helper.css('z-index', 1000); // Ensure dragged item is on top
				},
				stop: function (event, ui) {
					$(this).css('z-index', 1); // Reset z-index
				},
			});
		}
		if (item.action == 'updateOtherBones') {
			$('.other-' + item.id).text(item.value + '%');

			$('.bpm-red-num').text(item.bpm);
			$('.medic-systemstatus-green-text').text(item.status);

			if (item.value > 90) {
				$('.other_' + item.id).addClass('active');
			} else {
				$('.other_' + item.id).removeClass('active');
			}

			if (item.isDead) {
				$('.medic-systemstatus-green-text').addClass('active');
			} else {
				$('.medic-systemstatus-green-text').removeClass('active');
			}
		}
		if (item.action == 'hide') {
			if (item.value) {
				$('.press-get-help-container').hide();
			} else {
				$('.press-get-help-container').show();
			}
		}
		if (item.action == 'last') {
			if (item.value) {
				$('.press-get-help-container-last').hide();
			} else {
				$('.press-get-help-container-last').css('display', 'flex');
			}
		}
		if (item.action == 'openMarket') {
			$('.pages').hide();
			$('body').show();
			$('.page-3').show();

			$('.navbar-user-cash').text(formatBalance(item.money));
		}
		if (item.action == 'updateMarket') {
			$('.navbar-user-name').text(item.name);
			$('.navbar-user-img').attr('src', item.mugshot);
		}
		if (item.action == 'addItemMarket') {
			let div =
				`<div class="shop-item item_` +
				item.id +
				`">
			<div class="product-name">` +
				item.value.label +
				`</div>
			<div class="product-info">Health</div>
			<img src="public/items/` +
				item.id +
				`.png" class="shop-item-product-img">
			<input value = "1" type="text" class="product-amount-inp itemInput_` +
				item.id +
				`" placeholder="Amount...">
			<div onclick="buyItem('` +
				item.id +
				`', '` +
				item.value.price +
				`'), 'cash'" class="product-green-cash-btn itemPrice_` +
				item.id +
				`">` +
				formatBalance(item.value.price) +
				`</div>

				<div onclick="buyItem('` +
				item.id +
				`', '` +
				item.value.price +
				`', 'bank')" class="product-green-bank-btn itemPrice_` +
				item.id +
				`">` +
				formatBalance(item.value.price) +
				`</div>
			</div>
			</div>
	
			`;

			$('.shop-items-container').append(div);

			$(document).ready(function () {
				$('.itemInput_' + item.id).on('input', function () {
					var amount = $('.itemInput_' + item.id).val();
					var result = amount * item.value.price;

					$('.itemPrice_' + item.id).text(formatBalance(result));
				});
			});
		}
		if (item.action == 'updateTime') {
			$('.top-clock').text(item.time);
			$('.top-clock-2').text(item.time);
		}
	});
});

function buyItem(item, price, method) {
	let amount = $('.itemInput_' + item).val();
	console.log(amount, item);
	if (parseInt(amount) > 0) {
		$.post(
			`https://${GetParentResourceName()}/buyItem`,
			JSON.stringify({
				item: item,
				amount: amount,
				price: price,
				method: method,
			}),
			function (response) {
				if (response) {
					$('.itemInput_' + item).val(1);
					$('.itemPrice_' + item).text(formatBalance(parseInt(price)));
				}
			}
		);
	}
}

function action(event) {
	if (event == 'stretcher') {
		$('.bottom-besgen-main').hide();
		$('.bottom-besgen-props').hide();
		$('.bottom-besgen-stretcher').show();
	} else if (event == 'prop') {
		$('.bottom-besgen-main').hide();
		$('.bottom-besgen-stretcher').hide();
		$('.bottom-besgen-props').show();
	} else {
		$('.pages').hide();

		$.post(
			`https://${GetParentResourceName()}/action`,
			JSON.stringify({
				action: event,
			})
		);

		back();
	}
}

function back() {
	$('.bottom-besgen-main').show();
	$('.bottom-besgen-stretcher').hide();
	$('.bottom-besgen-props').hide();
}

function details(name, id, reason, callId) {
	$('.pop-up-list-item-text').text(name);
	$('.pop-up-list-item-num').text(id);
	$('.close-reason-content-text').text(reason);

	$('.home-page-content-pop-up-1').show();

	targetId = callId;
}

function closeDetails() {
	$('.home-page-content-pop-up-1').hide();
}

function selectPlayer(id) {
	if (PlayersPage) {
		$('.give-select-box').remove();

		$.post(
			`https://${GetParentResourceName()}/selectPlayer`,
			JSON.stringify({
				id: id,
			})
		);

		$('.give-select-box-container').removeClass('active');

		target['player'] = id;

		setTimeout(function () {
			PlayersPage = false;
		}, 100);
	}
}

function camera() {
	$.post(`https://${GetParentResourceName()}/camera`, JSON.stringify({}));
}

function selectInvoice(id, price) {
	if (billPage) {
		$('.give-select-box-billing').remove();

		$.post(
			`https://${GetParentResourceName()}/selectInvoice`,
			JSON.stringify({
				id: id,
			})
		);

		$('.give-select-box-container-billing').removeClass('active');

		$('.give-inp').val(formatBalance(parseInt(price)));

		target['invoice'] = id;

		setTimeout(function () {
			billPage = false;
		}, 100);
	}
}

function mark() {
	$.post(
		`https://${GetParentResourceName()}/mark`,
		JSON.stringify({
			id: targetId,
		})
	);

	$('.home-page-content-pop-up-1').hide();
}

function removeInvoice(id) {
	$.post(
		`https://${GetParentResourceName()}/removeInvoice`,
		JSON.stringify({
			id: id,
		})
	);
}

function deleteCall() {
	$.post(
		`https://${GetParentResourceName()}/deleteCall`,
		JSON.stringify({
			id: targetId,
		})
	);

	$('.home-page-content-pop-up-1').hide();
}

function call() {
	let name = $('.medic-call-name-inp').val();
	let reason = $('.call-reason-content-text').val();

	if (name && reason) {
		$.post(
			`https://${GetParentResourceName()}/call`,
			JSON.stringify({
				name: name,
				reason: reason,
			})
		);

		exit();
	}
}

function infoPage() {
	$('.home-page-content-1').hide();
	$('.home-page-content-2').show();
	$('.home-page-content-3').hide();

	$('.buttons').removeClass('active');
	$('.navbar-bell-icon-box').addClass('active');
}

function mainPage() {
	$('.home-page-content-1').show();
	$('.home-page-content-2').hide();
	$('.home-page-content-3').hide();

	$('.buttons').removeClass('active');
	$('.navbar-home').addClass('active');
}

function billsPage() {
	$('.home-page-content-1').hide();
	$('.home-page-content-2').hide();
	$('.home-page-content-3').show();

	$('.buttons').removeClass('active');
	$('.navbar-list-icon-box').addClass('active');
}

function openBills() {
	if (!billPage) {
		$('.give-select-box-container-billing').addClass('active');
		billPage = true;
	}
}

function openPlayers() {
	if (!PlayersPage) {
		$('.give-select-box-container').addClass('active');
		PlayersPage = true;
	}
}

function sendBill() {
	let invoice = target['invoice'];
	let player = target['player'];

	console.log(invoice, player);

	if (invoice && player) {
		$.post(
			`https://${GetParentResourceName()}/sendBill`,
			JSON.stringify({
				invoice: invoice,
				player: player,
			})
		);

		$('.name-inp').val('');
		$('.value-inp').val('');
	}
}

function createBill() {
	let name = $('.name-inp').val();
	let value = parseInt($('.value-inp').val());

	if (name && value) {
		$.post(
			`https://${GetParentResourceName()}/addBill`,
			JSON.stringify({
				name: name,
				price: value,
			})
		);

		$('.name-inp').val('');
		$('.value-inp').val('');
	}
}

window.addEventListener('keyup', (event) => {
	event.preventDefault();
	if (event.key == 'Escape') {
		exit();
	}
});

function exit() {
	$('.medic-call-name-inp').val('');
	$('.call-reason-content-text').val('');

	$('.pages').hide();
	$('body').hide();

	$('.home-page-content-2').hide();
	$('.home-page-content-1').hide();
	$('.main-container').hide();

	$('.delete').remove();

	back();

	target = {
		player: undefined,
		invoice: undefined,
	};

	$.post(`https://${GetParentResourceName()}/exit`, JSON.stringify({}));
}

function formatTime(seconds) {
	const minutes = Math.floor(seconds / 60);
	const remainingSeconds = seconds % 60;

	const formattedMinutes = String(minutes).padStart(2, '0');
	const formattedSeconds = String(remainingSeconds).padStart(2, '0');

	return `${formattedMinutes}:${formattedSeconds}`;
}

function updateDateTime() {
	const now = new Date();
	const hours = now.getHours();
	const minutes = String(now.getMinutes()).padStart(2, '0');
	const day = now.toLocaleString('en-US', { weekday: 'short' });
	const month = now.toLocaleString('en-US', { month: 'short' });
	const date = now.getDate();

	$('.top-month').text(day + ' ' + month + ' ' + date);

	$('.top-month-2').text(day + ' ' + month + ' ' + date);
}

setInterval(updateDateTime, 60000);

updateDateTime();

function formatBalance(balance) {
	var formatter = new Intl.NumberFormat('en-US', {
		style: 'currency',
		currency: 'USD',
	});
	return formatter.format(balance);
}

$('.healing-box').droppable({
	drop: function (event, ui) {
		$(this).removeClass('active');
		let droppedItemId = ui.draggable.data('id');
		let dropZoneId = $(this).data('id');

		$.post(
			`https://${GetParentResourceName()}/useItem`,
			JSON.stringify({
				item: droppedItemId,
				part: dropZoneId,
			})
		);

		ui.helper.remove();
	},
	over: function (event, ui) {
		$(this).addClass('active');
	},
	out: function (event, ui) {
		$(this).removeClass('active');
	},
});
