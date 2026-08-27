# frozen_string_literal: true


RSpec.describe 'PaymentProcessor' do
    describe '#double' do
    it 'allows stubbing methods on a double for PaymentProcessor' do
      payment = instance_double('PaymentProcessor')
      allow(payment)
      .to receive(:gateway)
      .and_return('Purchase successful')

      payment.gateway

      expect(payment)
      .to have_received(:gateway)
    end
  end
end

